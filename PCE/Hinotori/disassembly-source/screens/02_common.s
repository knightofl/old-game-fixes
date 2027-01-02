; =============================================================================================
; 색 애니메이션, 객체 B 만들기, 무기 위력 등 공용 루틴
; screens/main.s가 읽는 조각. 줄 끝 주석 = 원본 뱅크:주소, 원본 Z80 명령, 설명. 읽는 법은 README.md.
; =============================================================================================

.segment "SCRCODE"

; ---- anim_colors   원본 1:70FD  (원본 파일 30FDh)
; 두 색 목록을 번갈아 적용한다. 입력: IX, B = 카운터 마스크, DE = 다른 색 목록. 파괴: AF, B, DE, HL
; (카운터 & B)가 0이면 DE의 색, 아니면 타입의 원래 색. 뱅크 2, 3, 6에서 호출.
z_anim_colors:
    ldy #$60                        ; 1:70FD inc (ix+060h)                      +60h: 애니메이션 카운터
    lda (zIX),y
    inc a
    sta (zIX),y
    lda (zIX),y                     ; 1:7100 ld a,(ix+060h)
    and zB0                         ; 1:7103 and b                              B는 바꾸는 주기를 정하는 비트
    bne *+5                         ; 1:7104 jp z,obj_write_sprite_colors       0이면 DE의 색 목록
    jmp z_obj_write_sprite_colors
    ldx #<(d_tbl_obj_a_colors)      ; 1:7107 ld de,tbl_obj_a_colors             아니면 타입의 원래 색
    stx zE0
    ldx #>(d_tbl_obj_a_colors)
    stx zD0
    jmp z_obj_set_colors            ; 1:710A jp obj_set_colors

; ---- spawn_obj_b_kind_from_b   원본 1:7349  (원본 파일 3349h)
; B에 준 종류로 객체 B를 만든다.
; 호출: 뱅크 6 AFEDh(엔딩 비행 장면, 종류 9). 위치 표나 인자는 쓰지 않는다.
z_spawn_obj_b_kind_from_b:
                                    ; 1:7349 ld a,c                             바로 덮어쓰이므로 효과 없음
    lda zB0                         ; 1:734A ld a,b                             만들 종류
    sta g_spawn_kind                ; 1:734B ld (g_spawn_kind),a                초기화 분기에서 쓸 종류
    bra z_spawn_obj_b_by_kind       ; 1:734E jr spawn_obj_b_by_kind             생성으로

; ---- spawn_obj_b_by_kind   원본 1:735F  (원본 파일 335Fh)
; 종류에 맞는 빈 칸을 찾아 IX로 잡고 종류별 초기화 루틴으로 점프한다.
; 입력: A = 종류(칸 선택용), g_spawn_kind = 종류(분기용), g_spawn_param = 인자. 출력: IX = 새 객체 B
; 종류 6~1Fh는 0~5번 칸, 1~5는 6·7번 칸을 쓴다. 빈 칸이 없으면 아무것도 만들지 않는다.
z_spawn_obj_b_by_kind:
    cmp #$20                        ; 1:735F cp 020h                            표에 있는 범위(1Fh 이하)인지 검사
    bcs z_L_73BD                    ; 1:7361 jp nc,L_73BD                       20h 이상: 표를 쓰지 않는 경로
    cmp #$06                        ; 1:7364 cp 006h                            6보다 작은지 검사
    bcc z_L_7450                    ; 1:7366 jp c,L_7450                        종류 1~5: 6·7번 칸에서 찾음
    jsr z_obj_b_find_free_slot      ; 1:7369 call obj_b_find_free_slot          0~5번 칸에서 빈 칸을 찾음
    beq r1_736C                     ; 1:736C ret nz                             빈 칸이 없음
    rts
r1_736C:
    ldx zH0                         ; 1:736D push hl                            IX = 새 객체
    phx
    ldx zL0
    phx
    plx                             ; 1:736E pop ix
    stx zIX
    plx
    stx zIX+1
    ldy #$40                        ; 1:7370 ld (ix+040h),b                     +40h = 남은 칸 수 (6~1). 갱신 때 칸 번호로 다시 씀
    lda zB0
    sta (zIX),y

; 그림 부품을 비우고 종류별 초기화로 간다. HL = 객체의 시작 주소.
z_L_7373:
    smb5 zL0                        ; 1:7373 set 5,l                            객체 +20h = 첫 부품
    cla                             ; 1:7375 xor a
    sta (zHL0)                      ; 1:7376 ld (hl),a                          부품 종류 0 = 부품 없음
    lda g_spawn_kind                ; 1:7377 ld a,(g_spawn_kind)                만들 종류
    dec a                           ; 1:737A dec a                              표는 종류 1부터 시작
    asl a                           ; 1:737B call jump_inline_table             바로 뒤의 주소표로 점프 (돌아오지 않음)
    tax
    jmp (t_1_737B,x)

; 종류 20h 이상일 때의 경로. 빈 칸을 찾지만 결과 HL을 IX로 옮기지 않아 호출자의 IX가 가리키는 곳을 초기화한다.
; 배치 목록에는 이런 종류가 없어 실제로 오는 경우를 찾지 못했다.
z_L_73BD:
    jsr z_obj_b_find_free_slot      ; 1:73BD call obj_b_find_free_slot          찾은 결과(HL, Z)를 쓰지 않음
    jmp z_obj_b_init_slot           ; 1:73C0 jp obj_b_init_slot                 IX가 가리키는 칸을 초기화

; 종류 1~5의 생성: 6·7번 칸(D300h, D380h)에서 빈 칸을 찾는다. 735Fh에서 온다.
; 종류 0이 오면 표 색인이 FFh가 되어 코드 바이트를 주소로 읽지만, 실제로 오는 배치 항목은 없다.
z_L_7450:
    jsr z_obj_b_find_free_slot_d300 ; 1:7450 call obj_b_find_free_slot_d300     6·7번 칸에서 빈 칸을 찾음
    beq r1_7453                     ; 1:7453 ret nz                             빈 칸이 없음
    rts
r1_7453:
    ldx zH0                         ; 1:7454 push hl                            IX = 새 객체
    phx
    ldx zL0
    phx
    plx                             ; 1:7455 pop ix
    stx zIX
    plx
    stx zIX+1
    ldy #$40                        ; 1:7457 ld (ix+040h),b                     +40h = 남은 칸 수 (2~1)
    lda zB0
    sta (zIX),y
    bra z_L_7373                    ; 1:745A jp L_7373                          부품을 비우고 초기화로

; ---- obj_b_free   원본 1:75CC  (원본 파일 35CCh)
; 객체 B를 없앤다. 입력: IX = 객체. 호출: 뱅크 2, 3, 6의 객체 B 처리. 파괴: A, B, DE, HL
; 실제 효과는 종류 바이트를 0으로 만드는 것뿐이다. 이미 그려진 배경 그림은 지우지 않는다.
z_obj_b_free:
    ldx zIX+1                       ; 1:75CC push ix                            HL = 객체
    phx
    ldx zIX
    phx
    plx                             ; 1:75CE pop hl
    stx zL0
    plx
    stx zH0
    bra z_L_75D4                    ; 1:75CF jr L_75D4                          종류를 지우는 곳으로

; 종류를 지우고 부품 4개를 훑는다. 이 루프는 메모리를 바꾸지 않으며 의도대로 동작하지 않는다.
; RET Z가 LD 뒤에 있어 부품 종류가 아니라 앞 명령의 Z를 본다. bit6이 없는 부품을 만나면 다음 부품에서 끝난다.
z_L_75D4:
    cla                             ; 1:75D4 ld (hl),000h                       종류 0 = 빈 칸
    sta (zHL0)
                                    ; 1:75D6 set 5,l                            HL = 객체 +20h (첫 부품)
; [이식] 이 뒤의 부품 훑기는 아무 효과가 없는 코드(원본의 버그)라서 여기서 돌아간다.
;        원본 1:75D8~75F0: ld de,00008h / ld b,004h / ld a,(hl) / ret z / and 040h / jr z,L_75ED … 모두 15개
    rts                             ; 1:75D8 ret

; z_obj_b_part_save_bg_x = 원본 1:7662 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_obj_b_part_save_bg_x:
                                    ; 1:7662 exx                                HL = 부품 +1
    ldx zH0                         ; 1:7663 push hl
    phx
    ldx zL0
    phx
                                    ; 1:7664 exx                                보조 쪽에서 저장 위치를 계산
    jsr z_bg_save_vram_pos_from_ix40_x ; 1:7665 call bg_save_vram_pos_from_ix40    L = 저장 칸 번호, DE = 저장 위치 (D = X, E = Y)
                                    ; 1:7668 exx                                부품 주소를 다시 보관
    plx                             ; 1:7669 pop hl
    stx zL0
    plx
    stx zH0
    ldx zH0                         ; 1:766A push hl
    phx
    ldx zL0
    phx
                                    ; 1:766B exx
    ldx zH1                         ; 1:766C push hl                            저장 칸 번호를 보관
    phx
    ldx zL1
    phx
    ldx zD1                         ; 1:766D push de                            저장 위치를 보관
    phx
    ldx zE1
    phx
                                    ; 1:766E exx                                HL = 부품 +1
    jsr z_obj_b_part_read_copy_params ; 1:766F call obj_b_part_read_copy_params   DE = 화면 위치, BC = 크기
    lda #$04                        ; 1:7672 ld a,004h                          원본 페이지 0, 대상 페이지 1
    ldx zE0                         ; 1:7674 ex de,hl                           HL = 화면 위치 (복사 원본)
    stx zL0
    ldx zD0
    stx zH0
    plx                             ; 1:7675 pop de                             DE = 저장 위치 (복사 대상)
    stx zE0
    plx
    stx zD0
    ldx zD0                         ; 1:7676 push de
    phx
    ldx zE0
    phx
    ldx zH0                         ; 1:7677 push hl                            화면 위치를 뒤에서 쓰려고 보관
    phx
    ldx zL0
    phx
    jsr q_vdp_copy_rect_wrap_sy     ; 1:7678 call vdp_copy_rect_wrap_sy         원본 Y가 256을 넘으면 둘로 나누어 복사
    plx                             ; 1:767B pop bc                             BC = 화면 위치 (B = X, C = Y)
    stx zC0
    plx
    stx zB0
    plx                             ; 1:767C pop de                             DE = 저장 위치
    stx zE0
    plx
    stx zD0
    plx                             ; 1:767D pop hl
    stx zL0
    plx
    lda zL0                         ; 1:767E ld a,l                             A = 저장 칸 번호
    plx                             ; 1:767F pop hl                             HL = 부품 +1
    stx zL0
    plx
    stx zH0
    dec zL0                         ; 1:7680 dec l
    sax                             ; 1:7681 ld (hl),047h                       종류 7(복원) + bit6(배경을 저장해 둠)
    lda #$47
    sta (zHL0)
    sax
    inc zL0                         ; 1:7683 inc l
    sax                             ; 1:7684 ld (hl),c                          dy 자리에 VRAM Y (스크롤이 더해진 값)
    lda zC0
    sta (zHL0)
    sax
    inc zL0                         ; 1:7685 inc l
    sax                             ; 1:7686 ld (hl),b                          dx 자리에 화면 X
    lda zB0
    sta (zHL0)
    sax
    inc zL0                         ; 1:7687 inc l                              높이와 너비는 그대로 둠
    inc zL0                         ; 1:7688 inc l
    inc zL0                         ; 1:7689 inc l
    sax                             ; 1:768A ld (hl),e                          원본 Y 자리에 저장 위치 Y
    lda zE0
    sta (zHL0)
    sax
    inc zL0                         ; 1:768B inc l
    sax                             ; 1:768C ld (hl),d                          원본 X 자리에 저장 위치 X
    lda zD0
    sta (zHL0)
    sax
    inc zL0                         ; 1:768D inc l
    sta (zHL0)                      ; 1:768E ld (hl),a                          마지막 바이트에 저장 칸 번호
    rmb0 zXP                        ; 1:768F ret
    rts

; z_obj_b_part_copy_page1_x = 원본 1:7690 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_obj_b_part_copy_page1_x:
                                    ; 1:7690 exx                                HL = 부품 +1
    jsr z_obj_b_part_read_copy_params ; 1:7691 call obj_b_part_read_copy_params   DE = 화면 위치, BC = 크기, HL = 원본
    lda #$01                        ; 1:7694 ld a,001h                          원본 페이지 1, 대상 페이지 0
    rmb0 zXP                        ; 1:7696 jp vdp_copy_rect_wrap_dy           대상 Y가 256을 넘으면 둘로 나누어 복사
    jmp q_vdp_copy_rect_wrap_dy

; z_obj_b_part_copy_page1_transparent_x = 원본 1:7699 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_obj_b_part_copy_page1_transparent_x:
                                    ; 1:7699 exx                                HL = 부품 +1
    jsr z_obj_b_part_read_copy_params ; 1:769A call obj_b_part_read_copy_params   DE = 화면 위치, BC = 크기, HL = 원본
    lda #$48                        ; 1:769D ld a,048h                          원본 페이지 1, 대상 페이지 0, 논리 연산 TIMP
    rmb0 zXP                        ; 1:769F jp vdp_copy_logical_wrap_dy        LMMM 복사 (Y가 넘으면 둘로 나눔)
    jmp q_vdp_copy_logical_wrap_dy

; z_obj_b_part_restore_bg_x = 원본 1:76A4 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_obj_b_part_restore_bg_x:
                                    ; 1:76A4 exx                                HL = 부품 +1
    lda (zHL0)                      ; 1:76A5 ld e,(hl)                          E = 저장해 둔 VRAM Y
    sta zE0
    inc zL0                         ; 1:76A6 inc l
    lda (zHL0)                      ; 1:76A7 ld d,(hl)                          D = 화면 X
    sta zD0
    inc zL0                         ; 1:76A8 inc l
    lda (zHL0)                      ; 1:76A9 ld c,(hl)                          C = 높이
    sta zC0
    inc zL0                         ; 1:76AA inc l
    lda (zHL0)                      ; 1:76AB ld b,(hl)                          B = 너비
    sta zB0
    inc zL0                         ; 1:76AC inc l
    ldx zD0                         ; 1:76AD push de                            화면 위치를 보관
    phx
    ldx zE0
    phx
    lda (zHL0)                      ; 1:76AE ld e,(hl)                          저장 위치 Y
    sta zE0
    inc zL0                         ; 1:76AF inc l
    lda (zHL0)                      ; 1:76B0 ld d,(hl)                          저장 위치 X
    sta zD0
    inc zL0                         ; 1:76B1 inc l
    lda (zHL0)                      ; 1:76B2 ld a,(hl)                          저장 칸 번호
    ldx zE0                         ; 1:76B3 ex de,hl                           HL = 저장 위치 (복사 원본)
    stx zL0
    ldx zD0
    stx zH0
    plx                             ; 1:76B4 pop de                             DE = 화면 위치 (복사 대상)
    stx zE0
    plx
    stx zD0
    pha                             ; 1:76B5 push af
    php
    lda #$01                        ; 1:76B6 ld a,001h                          원본 페이지 1, 대상 페이지 0
    jsr q_vdp_copy_rect_wrap_dy     ; 1:76B8 call vdp_copy_rect_wrap_dy         배경 복원
    ply                             ; 1:76BB pop af
    pla
    ora #$80                        ; 1:76BC or 080h                            칸 번호를 CB80h 배열의 하위 주소로
    sta zL0                         ; 1:76BE ld l,a
; [이식] 저장 칸 사용표가 RAM의 다른 페이지로 옮겨져서 상위 바이트를 새 자리로 바꿨다 (값은 어셈블러가 계산).
;        원본 1:76BF~76C0: ld h,0cbh
    ldx #>g_spawn_index             ; 1:76BF ld h,hi(0CB00h)
    stx zH0
    cla                             ; 1:76C1 ld (hl),000h                       0 = 빈 저장 칸
    sta (zHL0)
    rmb0 zXP                        ; 1:76C3 ret
    rts

; z_obj_b_part_fill_rect_x = 원본 1:76D0 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_obj_b_part_fill_rect_x:
                                    ; 1:76D0 exx                                HL = 부품 +1
    jsr z_obj_b_part_read_copy_params ; 1:76D1 call obj_b_part_read_copy_params   DE = 화면 위치, BC = 크기, HL = 원본 필드
    ldx zL0                         ; 1:76D4 ex de,hl                           HL = 화면 위치, D = 원본 X 필드
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
    lda zD0                         ; 1:76D5 ld a,d                             색 바이트 (두 픽셀)
    stz zD0                         ; 1:76D6 ld d,000h                          대상 페이지 0
    rmb0 zXP                        ; 1:76D8 jp vdp_fill_rect_wrap_dy           대상 Y가 256을 넘으면 둘로 나누어 칠함
    jmp q_vdp_fill_rect_wrap_dy

; z_obj_b_part_fill_ring_x = 원본 1:76DB (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_obj_b_part_fill_ring_x:
                                    ; 1:76DB exx                                HL = 부품 +1
    jsr z_obj_b_part_read_copy_params ; 1:76DC call obj_b_part_read_copy_params   DE = 화면 위치, BC = 크기, L = 타일 번호
    lda g_vscroll_px                ; 1:76DF ld a,(g_vscroll_px)                앞에서 더한 세로 스크롤
    eor #$FF                        ; 1:76E2 neg                                부호를 바꿈
    inc a
    clc                             ; 1:76E4 add a,e                            스크롤을 빼서 화면 기준 Y로 되돌림
    adc zE0
    sta zE0                         ; 1:76E5 ld e,a
    lda zB0                         ; 1:76E6 ld a,b                             너비 (픽셀)
    lsr a                           ; 1:76E7 rrca                               8로 나눔
    lsr a                           ; 1:76E8 rrca
    lsr a                           ; 1:76E9 rrca
    and #$1F                        ; 1:76EA and 01fh                           너비 (타일 수)
    sta zB0                         ; 1:76EC ld b,a
    lda zC0                         ; 1:76ED ld a,c                             높이 (픽셀)
    lsr a                           ; 1:76EE rrca                               8로 나눔
    lsr a                           ; 1:76EF rrca
    lsr a                           ; 1:76F0 rrca
    and #$1F                        ; 1:76F1 and 01fh                           높이 (타일 수)
    sta zC0                         ; 1:76F3 ld c,a
    lda zL0                         ; 1:76F4 ld a,l                             채울 타일 번호
    jmp z_ring_fill_tile_rect       ; 1:76F5 jp ring_fill_tile_rect             ring_fill_tile_rect가 스크롤을 다시 더함

; z_L_76F8_x = 원본 1:76F8 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_76F8_x:
    ldx #<$0004                     ; 1:76F8 ld de,00004h                       읽는 간격 4바이트
    stx zE1
    stz zD1

; z_L_76FB_x = 원본 1:76FB (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_76FB_x:
    cmp (zHL1)                      ; 1:76FB cp (hl)
    bcc r1_76FC_2                   ; 1:76FC ret nc                             값이 A 이하이면 끝
    smb0 zXP
    rts
r1_76FC_2:
    clc                             ; 1:76FD add hl,de                          다음 바이트
    sax
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
    sax
    dec zB1                         ; 1:76FE djnz L_76FB
    bne z_L_76FB_x
    smb0 zXP                        ; 1:7700 ret
    rts

; ---- shot_power_apply   원본 1:7FA9  (원본 파일 3FA9h)
; 사격 단계에 맞는 동시 발사 수와 탄 수명을 정한다. 입력: g_shot_power. 파괴: A, DE, HL.
; 단계의 범위 검사는 없다. 뱅크 1(데모), 2(자동 연사), 6(암호, 키워드)에서도 부른다.
z_shot_power_apply:
    lda g_shot_power                ; 1:7FA9 ld a,(g_shot_power)                사격 단계 (0~2가 정상 항목)
    ldx #<(d_tbl_shot_power)        ; 1:7FAC ld de,tbl_shot_power
    stx zE0
    ldx #>(d_tbl_shot_power)
    stx zD0
    jsr z_read_word_table_de        ; 1:7FAF call read_word_table_de            E = 동시 발사 수, D = 수명
    lda zE0                         ; 1:7FB2 ld a,e
    sta g_shot_max                  ; 1:7FB3 ld (g_shot_max),a                  화면에 함께 있을 수 있는 탄 수
    lda zD0                         ; 1:7FB6 ld a,d
    sta g_shot_lifetime             ; 1:7FB7 ld (g_shot_lifetime),a             탄 수명(틱)
    rts                             ; 1:7FBA ret

; z_i6_AD79_x = 원본 6:AD79 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_i6_AD79_x:
    ldx #<(d_palette_ending_B0A0)   ; 6:AD79 ld hl,palette_ending_B0A0          비행 장면의 목표 팔레트
    stx zL1
    ldx #>(d_palette_ending_B0A0)
    stx zH1
    jsr z_ending_transition_with_flag_cd83_x ; 6:AD7C call ending_transition_with_flag_cd83
    lda g_ending_fade_done          ; 6:AD7F ld a,(g_ending_fade_done)          페이드가 끝났는지
                                    ; 6:AD82 or a
    bne r6_AD83_2                   ; 6:AD83 ret z                              아직 밝아지는 중
    smb0 zXP
    rts
r6_AD83_2:
    bra z_ending_next_step_x        ; 6:AD84 jr ending_next_step                단계 3으로

; z_i6_AD8F_x = 원본 6:AD8F (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_i6_AD8F_x:
    jsr z_ending_transition_x       ; 6:AD8F call ending_transition             어두워지는 쪽 페이드
    lda g_ending_fade_done          ; 6:AD92 ld a,(g_ending_fade_done)          페이드가 끝났는지
                                    ; 6:AD95 or a
    bne r6_AD96_2                   ; 6:AD96 ret z                              아직 어두워지는 중
    smb0 zXP
    rts
r6_AD96_2:
                                    ; 6:AD97 call map_setup                     스크롤 변수 초기화
    jsr z_screen_clear_and_enable_x ; 6:AD9A call screen_clear_and_enable       화면을 지우고 표시를 켠다
    jsr z_load_ending_tiles_picture2_x ; 6:AD9D call load_ending_tiles_picture2    둘째 장면의 타일
    jsr z_ending_clear_map_ring_x   ; 6:ADA0 call ending_clear_map_ring         배경 링 버퍼를 타일 0으로
    jsr z_ending_put_tile_block_16x14_x ; 6:ADA3 call ending_put_tile_block_16x14   16열 x 14행 그림을 놓는다
    jsr z_blit_ring_to_screen_x     ; 6:ADA6 call blit_ring_to_screen           링 버퍼 전체를 화면에 그린다
    jsr z_ending_spawn_sparkles_x   ; 6:ADA9 call ending_spawn_sparkles         타입 33h 객체 10개
    lda #$0F                        ; 6:ADAC ld a,00fh                          다음 단계의 대기 15틱

; z_b06_L_ADAE_x = 원본 6:ADAE (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_b06_L_ADAE_x:
    sta g_countdown                 ; 6:ADAE ld (g_countdown),a                 A = 다음 단계의 대기 틱

; z_ending_next_step_x = 원본 6:ADB1 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_ending_next_step_x:
    ldx #<g_ending_step             ; 6:ADB1 ld hl,g_ending_step
    stx zL1
    ldx #>g_ending_step
    stx zH1
    lda (zHL1)                      ; 6:ADB4 inc (hl)
    inc a
    sta (zHL1)
    smb0 zXP                        ; 6:ADB5 ret
    rts

; z_i6_ADC0_x = 원본 6:ADC0 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_i6_ADC0_x:
    ldx #<(d_palette_ending_B0C0)   ; 6:ADC0 ld hl,palette_ending_B0C0          글 장면의 목표 팔레트
    stx zL1
    ldx #>(d_palette_ending_B0C0)
    stx zH1
    jsr z_ending_transition_with_flag_cd83_x ; 6:ADC3 call ending_transition_with_flag_cd83
    lda g_ending_fade_done          ; 6:ADC6 ld a,(g_ending_fade_done)          페이드가 끝났는지
                                    ; 6:ADC9 or a
    bne r6_ADCA_2                   ; 6:ADCA ret z                              아직 밝아지는 중
    smb0 zXP
    rts
r6_ADCA_2:
    ldx #<(d_text_b06_A9D1)         ; 6:ADCB ld hl,text_b06_A9D1                글 1쪽
    stx zL1
    ldx #>(d_text_b06_A9D1)
    stx zH1
    jsr z_draw_text_list_scrolled_x ; 6:ADCE call draw_text_list_scrolled
    cla                             ; 6:ADD1 xor a                              0을 넣으면 256틱 대기
    bra z_b06_L_ADAE_x              ; 6:ADD2 jr b06_L_ADAE

; z_i6_ADD7_x = 원본 6:ADD7 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_i6_ADD7_x:
    lda g_ending_substep            ; 6:ADD7 ld a,(g_ending_substep)            글 넘기기의 부단계
    dec a                           ; 6:ADDA dec a                              부단계 1이면 0, 2면 양수, 0이면 음수
    beq z_b06_L_ADFC_x              ; 6:ADDB jr z,b06_L_ADFC                    부단계 1: 어둡게
    bpl z_b06_L_AE1B_x              ; 6:ADDD jp p,b06_L_AE1B                    부단계 2: 밝게
    lda g_ending_page               ; 6:ADE0 ld a,(g_ending_page)               부단계 0: 지금 보이는 쪽
    cmp #$02                        ; 6:ADE3 cp 002h                            마지막 쪽(3쪽)까지 보였는지
    beq z_ending_next_step_x        ; 6:ADE5 jr z,ending_next_step              다 보였으면 단계 8로
    ldx #<g_countdown               ; 6:ADE7 ld hl,g_countdown                  한 쪽을 256틱 동안 보인다
    stx zL1
    ldx #>g_countdown
    stx zH1
    lda (zHL1)                      ; 6:ADEA dec (hl)
    dec a
    sta (zHL1)
    beq r6_ADEB_2                   ; 6:ADEB ret nz                             아직 읽는 시간
    smb0 zXP
    rts
r6_ADEB_2:
    ldx #<g_ending_color12          ; 6:ADEC ld hl,g_ending_color12             색 12의 현재값 = 흰색
    stx zL1
    ldx #>g_ending_color12
    stx zH1
    lda #$77                        ; 6:ADEF ld (hl),077h                       77h = 빨강 7, 파랑 7
    sta (zHL1)
    inc zL1                         ; 6:ADF1 inc hl
    bne m6_ADF1_2
    inc zH1
m6_ADF1_2:
    lda #$07                        ; 6:ADF2 ld (hl),007h                       07h = 초록 7
    sta (zHL1)

; z_b06_L_ADF4_x = 원본 6:ADF4 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_b06_L_ADF4_x:
    lda #$07                        ; 6:ADF4 ld a,007h                          7단계면 흰색과 검은색 사이를 다 간다
    sta g_ending_color_count        ; 6:ADF6 ld (g_ending_color_count),a
    bra z_b06_L_AEE3_x              ; 6:ADF9 jp b06_L_AEE3                      부단계를 1 올린다

; z_b06_L_ADFC_x = 원본 6:ADFC (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_b06_L_ADFC_x:
    jsr z_ending_fade_out_color12_x ; 6:ADFC call ending_fade_out_color12
    beq r6_ADFF_2                   ; 6:ADFF ret nz                             아직 어두워지는 중
    smb0 zXP
    rts
r6_ADFF_2:
    ldx #<$0090                     ; 6:AE00 ld hl,00090h                       지울 자리 x=0, y=90h
    stx zL1
    stz zH1
    ldx #<$0040                     ; 6:AE03 ld bc,00040h                       폭 256(0), 높이 40h
    stx zC1
    stz zB1
    cla                             ; 6:AE06 ld a,000h                          색 0으로 지운다
    jsr z_fill_rect_scrolled_x      ; 6:AE08 call fill_rect_scrolled
    ldx #<g_ending_page             ; 6:AE0B ld hl,g_ending_page                다음 쪽 번호
    stx zL1
    ldx #>g_ending_page
    stx zH1
    lda (zHL1)                      ; 6:AE0E inc (hl)
    inc a
    sta (zHL1)
    lda (zHL1)                      ; 6:AE0F ld a,(hl)
    ldx #<(d_tbl_text_ptr_b06_A9CB) ; 6:AE10 ld hl,tbl_text_ptr_b06_A9CB        글 쪽 주소 표
    stx zL1
    ldx #>(d_tbl_text_ptr_b06_A9CB)
    stx zH1
    jsr z_read_word_table_hl_x      ; 6:AE13 call read_word_table_hl            HL = 새 쪽의 주소
    jsr z_draw_text_list_scrolled_x ; 6:AE16 call draw_text_list_scrolled       색 12가 검은색이라 아직 보이지 않는다(추정)
    bra z_b06_L_ADF4_x              ; 6:AE19 jr b06_L_ADF4

; z_b06_L_AE1B_x = 원본 6:AE1B (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_b06_L_AE1B_x:
    jsr z_ending_fade_in_color12_x  ; 6:AE1B call ending_fade_in_color12
    beq r6_AE1E_2                   ; 6:AE1E ret nz                             아직 밝아지는 중
    smb0 zXP
    rts
r6_AE1E_2:
    cla                             ; 6:AE1F xor a
    sta g_countdown                 ; 6:AE20 ld (g_countdown),a                 0 = 256틱 대기
    sta g_ending_substep            ; 6:AE23 ld (g_ending_substep),a            부단계 0으로
    smb0 zXP                        ; 6:AE26 ret
    rts

; z_i6_AE2A_x = 원본 6:AE2A (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_i6_AE2A_x:
    lda g_ending_secret_shown       ; 6:AE2A ld a,(g_ending_secret_shown)       숨은 메시지를 이미 보였는지
                                    ; 6:AE2D and a
    bne r6_AE2E_2                   ; 6:AE2E call z,ending_hidden_message       아직이면 HOME 키 확인
    jsr z_ending_hidden_message_x
r6_AE2E_2:
    jmp z_ending_st_wait_countdown_x ; 6:AE31 jp ending_st_wait_countdown        대기 1 감소, 0이면 다음 단계

; z_b06_L_AEE3_x = 원본 6:AEE3 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_b06_L_AEE3_x:
    ldx #<g_ending_substep          ; 6:AEE3 ld hl,g_ending_substep
    stx zL1
    ldx #>g_ending_substep
    stx zH1
    lda (zHL1)                      ; 6:AEE6 inc (hl)
    inc a
    sta (zHL1)
    smb0 zXP                        ; 6:AEE7 ret
    rts

; z_i6_AF92_x = 원본 6:AF92 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_i6_AF92_x:
    jsr q_sprite_upload             ; 6:AF92 call sprite_upload                 스프라이트 속성을 VRAM으로
    smb0 zXP                        ; 6:AF95 ret
    rts

; z_objA_init_32_x = 원본 6:B1B6 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_32_x:
    ldy #$10                        ; 6:B1B6 ld (ix+010h),053h                  +10h 모양 번호
    lda #$53
    sta (zIX),y
    bra z_b06_L_B392_x              ; 6:B1BA jp b06_L_B392                      색 변화 위상을 난수로

; z_objA_init_31_x = 원본 6:B1BD (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_31_x:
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

; z_objA_init_33_x = 원본 6:B38A (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_33_x:
    ldy #$06                        ; 6:B38A ld (ix+006h),000h                  +6 = 0: 이동하지 않음
    cla
    sta (zIX),y
    ldy #$10                        ; 6:B38E ld (ix+010h),054h                  +10h 모양 번호
    lda #$54
    sta (zIX),y

; z_b06_L_B392_x = 원본 6:B392 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_b06_L_B392_x:
    jsr z_rnd_x                     ; 6:B392 call rnd
    ldy #$03                        ; 6:B395 add a,(ix+003h)                    y를 더한다
    clc
    adc (zIX),y
    ldy #$05                        ; 6:B398 adc a,(ix+005h)                    x와 올림을 더한다
    adc (zIX),y
    ldy #$60                        ; 6:B39B ld (ix+060h),a                     +60h 색 변화 카운터
    sta (zIX),y
    rts                             ; 6:B39E ret

; ---- draw_text_list_scrolled   원본 0:4FBE  (원본 파일 0FBEh)
; draw_text_list와 같은 일을 하되 y에 g_vscroll_px를 더해, 스크롤된 화면의 제 위치에 그린다.
; 글자의 색 0은 투명하게 처리되고, 제어 코드 FDh(상대 이동)를 더 쓸 수 있다.
; 입력: HL = 목록. 출력: HL = FFh 다음 주소. 파괴: AF, BC, DE, AF'
; 게임 오버·일시정지(뱅크 0), 암호·엔딩(뱅크 6), 무기 구입 창(뱅크 9)이 부른다.
z_draw_text_list_scrolled:
    ldx #$FF                        ; 0:4FBE ld c,0ffh                          문자 마스크 FFh: 그리기
    stx zC0
    bra z_L_4FC4                    ; 0:4FC0 jr L_4FC4
z_L_4FC4:
    lda (zHL0)                      ; 0:4FC4 ld d,(hl)                          D = 첫 글자의 x
    sta zD0
    inc zL0                         ; 0:4FC5 inc hl
    bne m0_4FC5
    inc zH0
m0_4FC5:
    lda (zHL0)                      ; 0:4FC6 ld e,(hl)                          E = y (화면 기준)
    sta zE0
    inc zL0                         ; 0:4FC7 inc hl
    bne m0_4FC7
    inc zH0
m0_4FC7:
    jmp z_draw_text_run_scrolled

; ---- obj_b_init_slot   원본 1:6134  (원본 파일 2134h)
; 객체 B 한 칸(80h바이트)을 초기화한다. 종류를 쓰고 나머지는 0, Y는 F8h(화면 바로 위)로 둔다.
; 입력: IX = 칸 주소, g_spawn_kind. 파괴: A, B, HL, F
; 칸이 80h바이트 경계에 있어 L만 올린다. 호출: 뱅크 2·3·6의 objB_init_xx, 뱅크 1 L_73BD
z_obj_b_init_slot:
    ldx zIX+1                       ; 1:6134 push ix                            HL = 칸의 첫 바이트
    phx
    ldx zIX
    phx
    plx                             ; 1:6136 pop hl
    stx zL0
    plx
    stx zH0
    lda g_spawn_kind                ; 1:6137 ld a,(g_spawn_kind)                만들 종류
    sta (zHL0)                      ; 1:613A ld (hl),a                          +00h = 종류
    cla                             ; 1:613B xor a
    inc zL0                         ; 1:613C inc l
    sta (zHL0)                      ; 1:613D ld (hl),a                          +01h 상태 = 0
    inc zL0                         ; 1:613E inc l
    sta (zHL0)                      ; 1:613F ld (hl),a                          +02h도 0
    inc zL0                         ; 1:6140 inc l
    sax                             ; 1:6141 ld (hl),0f8h                       +03h Y = F8h: 화면 위 8픽셀에서 시작
    lda #$F8
    sta (zHL0)
    sax
    ldx #$1F                        ; 1:6143 ld b,01fh                          31회 x 4바이트 = +04h~+7Fh
    stx zB0
z_L_6145:
    inc zL0                         ; 1:6145 inc l
    sta (zHL0)                      ; 1:6146 ld (hl),a                          A = 0으로 지운다
    inc zL0                         ; 1:6147 inc l
    sta (zHL0)                      ; 1:6148 ld (hl),a
    inc zL0                         ; 1:6149 inc l
    sta (zHL0)                      ; 1:614A ld (hl),a
    inc zL0                         ; 1:614B inc l
    sta (zHL0)                      ; 1:614C ld (hl),a
    dec zB0                         ; 1:614D djnz L_6145                        칸 끝까지 반복
    bne z_L_6145
    rts                             ; 1:614F ret

; ---- ring_fill_tile_rect   원본 1:631A  (원본 파일 231Ah)
; 지도 링 버퍼의 직사각형을 한 가지 타일로 채운다. VRAM은 바꾸지 않는다.
; 입력: A = 타일 번호, D/E = 화면 X/Y, B = 가로 타일 수, C = 세로 타일 수. 파괴: A, BC, DE, HL, AF'
; 세로는 링 끝에서 처음으로 돌지만 가로는 돌지 않는다. 오른쪽 끝을 넘으면 다음 행에 쓴다.
; 호출: obj_b_part_fill_ring, 뱅크 2 objB_door_clear_terrain(열린 문의 지형 제거)
z_ring_fill_tile_rect:
    sta zA2                         ; 1:631A ex af,af'                          타일 번호 보관
    jsr z_screen_to_ring_addr       ; 1:631B call screen_to_ring_addr           HL = 왼쪽 위 칸의 링 버퍼 주소
    lda zB0                         ; 1:631E ld a,b                             가로 수는 AF'에, 타일 번호는 A에 둔다
    ldx zA2                         ; 1:631F ex af,af'
    sta zA2
    txa
z_L_6320:
    ldx zA2                         ; 1:6320 ex af,af'                          행마다 가로 수를 꺼내
    sta zA2
    txa
    sta zB0                         ; 1:6321 ld b,a                             B에 다시 넣는다
    ldx zA2                         ; 1:6322 ex af,af'                          A = 타일 번호
    sta zA2
    txa
    ldx zH0                         ; 1:6323 push hl                            행의 첫 칸 보관
    phx
    ldx zL0
    phx
z_L_6324:
    sta (zHL0)                      ; 1:6324 ld (hl),a                          한 칸 채우기
    inc zL0                         ; 1:6325 inc hl
    bne m1_6325_2
    inc zH0
m1_6325_2:
    dec zB0                         ; 1:6326 djnz L_6324                        가로 수만큼 반복
    bne z_L_6324
    plx                             ; 1:6328 pop hl
    stx zL0
    plx
    stx zH0
    ldx #<$0020                     ; 1:6329 ld de,00020h                       링 버퍼 한 행 = 32칸
    stx zE0
    stz zD0
    clc                             ; 1:632C add hl,de
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
    rmb2 zH0                        ; 1:632D res 2,h                            E400h를 넘으면 E000h 쪽으로 되돌린다
    dec zC0                         ; 1:632F dec c                              남은 행 수
    bne z_L_6320                    ; 1:6330 jr nz,L_6320
    rmb0 zXP                        ; 1:6332 ret
    rts

; ---- obj_set_colors   원본 1:6EF3  (원본 파일 2EF3h)
; 객체 타입의 색 목록을 찾아 아래 obj_write_sprite_colors로 이어진다.
; 입력: IX, DE = 타입별 색 목록 포인터 표(tbl_obj_a_colors). 파괴: AF, B, DE, HL
z_obj_set_colors:
    lda (zIX)                       ; 1:6EF3 ld a,(ix+000h)                     +00h: 타입
    jsr z_read_word_table_de        ; 1:6EF6 call read_word_table_de            DE = 표[타입]: 색 목록 주소

; ---- obj_write_sprite_colors   원본 1:6EF9  (원본 파일 2EF9h)
; 색 목록(DE)을 스프라이트마다 한 바이트씩 항목의 색 칸(+25h부터 5바이트 간격)에 쓴다.
; 입력: IX, DE. 파괴: AF, B, DE, HL. 색의 bit7이 0이므로 다음 그리기 때 색 버퍼가 다시 채워진다.
z_obj_write_sprite_colors:
    ldy #$20                        ; 1:6EF9 ld b,(ix+020h)                     +20h: 스프라이트 수
    lda (zIX),y
    sta zB0
    lda zB0                         ; 1:6EFC ld a,b
                                    ; 1:6EFD and a
    bne r1_6EFE                     ; 1:6EFE ret z                              스프라이트가 없는 타입
    rts
r1_6EFE:
    ldx zIX+1                       ; 1:6EFF push ix
    phx
    ldx zIX
    phx
    plx                             ; 1:6F01 pop hl
    stx zL0
    plx
    stx zH0
    lda zL0                         ; 1:6F02 ld a,l
    clc                             ; 1:6F03 add a,025h                         +25h: 첫 스프라이트의 색
    adc #$25
    sta zL0                         ; 1:6F05 ld l,a
z_L_6F06:
    lda (zDE0)                      ; 1:6F06 ld a,(de)
    sta (zHL0)                      ; 1:6F07 ld (hl),a                          bit0~3 = 색, bit6 = CC
    inc zE0                         ; 1:6F08 inc de
    bne m1_6F08
    inc zD0
m1_6F08:
    lda zL0                         ; 1:6F09 ld a,l
    clc                             ; 1:6F0A add a,005h                         다음 항목의 색 칸
    adc #$05
    sta zL0                         ; 1:6F0C ld l,a
    dec zB0                         ; 1:6F0D djnz L_6F06                        스프라이트 수만큼
    bne z_L_6F06
    rts                             ; 1:6F0F ret

; z_ending_st_wait_countdown_x = 원본 6:ADB6 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_ending_st_wait_countdown_x:
    ldx #<g_countdown               ; 6:ADB6 ld hl,g_countdown                  이 단계 직전에 넣은 값부터 감소
    stx zL1
    ldx #>g_countdown
    stx zH1
    lda (zHL1)                      ; 6:ADB9 dec (hl)
    dec a
    sta (zHL1)
    beq r6_ADBA_2                   ; 6:ADBA ret nz                             아직 대기 중
    smb0 zXP
    rts
r6_ADBA_2:
    jmp z_ending_next_step_x        ; 6:ADBB jr ending_next_step

; z_add_hl_a_x = 원본 0:40A4 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_add_hl_a_x:
    clc                             ; 0:40A4 add a,l
    adc zL1
    sta zL1                         ; 0:40A5 ld l,a                             하위 바이트 합
    bcs r0_40A6_2                   ; 0:40A6 ret nc                             하위 바이트에서 자리올림이 없으면 끝
    rts
r0_40A6_2:
    inc zH1                         ; 0:40A7 inc h                              자리올림을 H에
    rts                             ; 0:40A8 ret

; ---- add_de_a   원본 0:40A9  (원본 파일 00A9h)
; DE에 A(0~255)를 더한다. add_hl_a의 DE판.
; 입력: DE, A. 출력: DE. 파괴: A, F. 뱅크 1, 9에서도 부른다.
z_add_de_a:
    clc                             ; 0:40A9 add a,e
    adc zE0
    sta zE0                         ; 0:40AA ld e,a
    bcs r0_40AB                     ; 0:40AB ret nc                             자리올림이 없으면 끝
    rts
r0_40AB:
    inc zD0                         ; 0:40AC inc d                              자리올림을 D에
    rts                             ; 0:40AD ret
