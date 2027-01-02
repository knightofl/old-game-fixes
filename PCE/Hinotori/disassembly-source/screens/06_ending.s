; =============================================================================================
; 엔딩
; screens/main.s가 읽는 조각. 줄 끝 주석 = 원본 뱅크:주소, 원본 Z80 명령, 설명. 읽는 법은 README.md.
; =============================================================================================

.segment "SCRCODE"

; ---- ending_update   원본 6:AD00  (원본 파일 CD00h)
; 엔딩의 한 틱을 처리한다. 프레임 카운터를 올리고 g_ending_step에 맞는 단계로 간다.
; 호출: 뱅크 0의 state12_ending. 뱅크 6이 A000h 창에 매핑된 상태다.
; 단계 처리기의 ret은 state12_ending로 돌아간다. 파괴: AF, DE, HL과 각 단계가 쓰는 레지스터.
z_ending_update:
    ldx #<g_play_frame_counter      ; 6:AD00 ld hl,g_play_frame_counter         점멸·색 변화·자막 간격의 기준 카운터
    stx zL0
    ldx #>g_play_frame_counter
    stx zH0
    lda (zHL0)                      ; 6:AD03 inc (hl)
    inc a
    sta (zHL0)
    lda g_ending_step               ; 6:AD04 ld a,(g_ending_step)               엔딩 단계 0~17
    asl a                           ; 6:AD07 call jump_inline_table             바로 뒤 표의 A번째 주소로 점프
    tax
    jmp (t_6_AD07,x)

; ---- ending_hidden_message   원본 6:AE34  (원본 파일 CE34h)
; HOME 키가 눌렸으면 글 자리를 지우고 숨은 메시지를 한 번만 보인다.
; 출력: g_ending_secret_shown = 1, g_countdown = 0(256틱). 호출: ending_st8_wait_hidden_key.
z_ending_hidden_message:
    lda #$08                        ; 6:AE34 ld a,008h                          키보드 행 8 (스페이스, HOME, INS, DEL, 방향키)
    jsr q_SNSMAT                    ; 6:AE36 call SNSMAT
    bit #$02                        ; 6:AE39 bit 1,a                            bit1 = HOME. 눌리면 0
    beq r6_AE3B                     ; 6:AE3B ret nz                             안 눌림
    rts
r6_AE3B:
    ldx #<$0090                     ; 6:AE3C ld hl,00090h                       지울 자리 x=0, y=90h
    stx zL0
    stz zH0
    ldx #<$0040                     ; 6:AE3F ld bc,00040h                       폭 256(0), 높이 40h
    stx zC0
    stz zB0
    cla                             ; 6:AE42 ld a,000h                          색 0으로 지운다
    jsr z_fill_rect_scrolled        ; 6:AE44 call fill_rect_scrolled
    lda #$34                        ; 6:AE47 ld a,034h                          효과음 34h
    jsr sound_request_filtered      ; 6:AE49 call sound_request_filtered
.ifdef KOREAN                       ; 한글판
; [이식] 한글판: 숨은 엔딩 메시지에 쓰는 글자를 담은 그림 시트를 먼저 올린다.
;        원본 6:AE4C~AE4E: ld hl,text_b06_AAB1
    ldx #<$000A                     ; 6:AE4C ld hl,10
    stx zL0
    stz zH0
    jsr q_load_tiles_at_block       ; 6:AE4C call load_tiles_at_block
    ldx #<(d_text_b06_AAB1)         ; 6:AE4C ld hl,text_b06_AAB1
.else                               ; 일본어판
    ldx #<(d_text_b06_AAB1)         ; 6:AE4C ld hl,text_b06_AAB1                숨은 메시지
.endif
    stx zL0
    ldx #>(d_text_b06_AAB1)
    stx zH0
    jsr z_draw_text_list_scrolled   ; 6:AE4F call draw_text_list_scrolled
    cla                             ; 6:AE52 xor a
    sta g_countdown                 ; 6:AE53 ld (g_countdown),a                 0 = 256틱을 다시 기다린다
    inc a                           ; 6:AE56 inc a
    sta g_ending_secret_shown       ; 6:AE57 ld (g_ending_secret_shown),a       다시 나오지 않게 표시
    rts                             ; 6:AE5A ret

; z_ending_hidden_message_x = 원본 6:AE34 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_ending_hidden_message_x:
    lda #$08                        ; 6:AE34 ld a,008h                          키보드 행 8 (스페이스, HOME, INS, DEL, 방향키)
    jsr q_SNSMAT                    ; 6:AE36 call SNSMAT
    bit #$02                        ; 6:AE39 bit 1,a                            bit1 = HOME. 눌리면 0
    beq r6_AE3B_2                   ; 6:AE3B ret nz                             안 눌림
    rts
r6_AE3B_2:
    ldx #<$0090                     ; 6:AE3C ld hl,00090h                       지울 자리 x=0, y=90h
    stx zL1
    stz zH1
    ldx #<$0040                     ; 6:AE3F ld bc,00040h                       폭 256(0), 높이 40h
    stx zC1
    stz zB1
    cla                             ; 6:AE42 ld a,000h                          색 0으로 지운다
    jsr z_fill_rect_scrolled_x      ; 6:AE44 call fill_rect_scrolled
    lda #$34                        ; 6:AE47 ld a,034h                          효과음 34h
    jsr sound_request_filtered      ; 6:AE49 call sound_request_filtered
.ifdef KOREAN                       ; 한글판
; [이식] 한글판: 숨은 엔딩 메시지에 쓰는 글자를 담은 그림 시트를 먼저 올린다.
;        원본 6:AE4C~AE4E: ld hl,text_b06_AAB1
    ldx #<$000A                     ; 6:AE4C ld hl,10
    stx zL1
    stz zH1
    jsr q_load_tiles_at_block       ; 6:AE4C call load_tiles_at_block
    ldx #<(d_text_b06_AAB1)         ; 6:AE4C ld hl,text_b06_AAB1
.else                               ; 일본어판
    ldx #<(d_text_b06_AAB1)         ; 6:AE4C ld hl,text_b06_AAB1                숨은 메시지
.endif
    stx zL1
    ldx #>(d_text_b06_AAB1)
    stx zH1
    jsr z_draw_text_list_scrolled_x ; 6:AE4F call draw_text_list_scrolled
    cla                             ; 6:AE52 xor a
    sta g_countdown                 ; 6:AE53 ld (g_countdown),a                 0 = 256틱을 다시 기다린다
    inc a                           ; 6:AE56 inc a
    sta g_ending_secret_shown       ; 6:AE57 ld (g_ending_secret_shown),a       다시 나오지 않게 표시
    rts                             ; 6:AE5A ret

; ---- ending_transition_with_flag_cd83   원본 6:AF3C  (원본 파일 CF3Ch)
; 목표 팔레트로 밝아지는 페이드를 진행한다. 아래 ending_transition으로 이어진다.
; 입력: HL = 목표 팔레트 32바이트(첫 틱에만 읽는다). 출력: 끝나면 g_ending_fade_done = 1.
z_ending_transition_with_flag_cd83:
    lda #$01                        ; 6:AF3C ld a,001h
    sta g_ending_fade_in            ; 6:AF3E ld (g_ending_fade_in),a            1 = 밝아지는 쪽

; ---- ending_transition   원본 6:AF41  (원본 파일 CF41h)
; 엔딩의 팔레트 페이드를 한 틱 진행한다. 끝날 때까지 매 틱 부른다.
; 입력: g_ending_fade_in(0 어둡게, 1 밝게), 밝게 할 때 HL = 목표 팔레트.
; 출력: g_ending_fade_done(1 = 끝남). 틱마다 팔레트 2색을 한 단계씩 바꾸므로 64틱이 걸린다.
z_ending_transition:
    lda g_ending_fade_step          ; 6:AF41 ld a,(g_ending_fade_step)          0 = 준비, 1 = 진행 중
    dec a                           ; 6:AF44 dec a
    beq z_b06_L_AF5E                ; 6:AF45 jr z,b06_L_AF5E                    준비가 끝났으면 진행
    ldx zH0                         ; 6:AF47 push hl
    phx
    ldx zL0
    phx
    jsr q_palette_fade_begin        ; 6:AF48 call palette_fade_begin            현재 팔레트를 읽고 카운터를 80h로
    plx                             ; 6:AF4B pop hl
    stx zL0
    plx
    stx zH0
    lda g_ending_fade_in            ; 6:AF4C ld a,(g_ending_fade_in)
                                    ; 6:AF4F and a
    beq z_b06_L_AF55                ; 6:AF50 jr z,b06_L_AF55                    어두워지는 쪽은 목표가 필요 없다
    jsr z_palette_fade_set_target   ; 6:AF52 call palette_fade_set_target       HL의 32바이트를 목표 팔레트로

; 첫 틱의 끝: 완료 표시를 지우고 진행 상태로 바꾼다.
z_b06_L_AF55:
    cla                             ; 6:AF55 xor a
    sta g_ending_fade_done          ; 6:AF56 ld (g_ending_fade_done),a          아직 끝나지 않음
    ldx #<g_ending_fade_step        ; 6:AF59 ld hl,g_ending_fade_step
    stx zL0
    ldx #>g_ending_fade_step
    stx zH0
    lda (zHL0)                      ; 6:AF5C inc (hl)                           준비에서 진행으로
    inc a
    sta (zHL0)
    rts                             ; 6:AF5D ret

; 둘째 틱부터: 방향에 맞게 2색씩 바꾼다.
z_b06_L_AF5E:
    lda g_ending_fade_in            ; 6:AF5E ld a,(g_ending_fade_in)
                                    ; 6:AF61 and a
    bne z_b06_L_AF74                ; 6:AF62 jr nz,b06_L_AF74                   1이면 밝아지는 쪽
    jsr z_palette_fade_out_2_entries ; 6:AF64 call palette_fade_out_2_entries    2색을 검은색 쪽으로 한 단계
    beq r6_AF67                     ; 6:AF67 ret nz                             카운터가 남아 있음
    rts
r6_AF67:

; 페이드가 끝났을 때: 방향과 진행 상태를 지우고 완료를 표시한다.
z_b06_L_AF68:
    cla                             ; 6:AF68 xor a
    sta g_ending_fade_in            ; 6:AF69 ld (g_ending_fade_in),a            다음 페이드의 기본은 어두워지는 쪽
    sta g_ending_fade_step          ; 6:AF6C ld (g_ending_fade_step),a          다음에는 준비부터
    inc a                           ; 6:AF6F inc a
    sta g_ending_fade_done          ; 6:AF70 ld (g_ending_fade_done),a          완료
    rts                             ; 6:AF73 ret

; 밝아지는 쪽: 2색을 목표에 한 단계 가깝게 하고, 카운터가 다 되면 위의 완료 처리로 간다.
z_b06_L_AF74:
    jsr z_palette_fade_in_2_entries ; 6:AF74 call palette_fade_in_2_entries     2색을 목표 쪽으로 한 단계
    beq r6_AF77                     ; 6:AF77 ret nz                             카운터가 남아 있음
    rts
r6_AF77:
    bra z_b06_L_AF68                ; 6:AF78 jr b06_L_AF68

; z_ending_transition_with_flag_cd83_x = 원본 6:AF3C (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_ending_transition_with_flag_cd83_x:
    lda #$01                        ; 6:AF3C ld a,001h
    sta g_ending_fade_in            ; 6:AF3E ld (g_ending_fade_in),a            1 = 밝아지는 쪽

; z_ending_transition_x = 원본 6:AF41 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_ending_transition_x:
    lda g_ending_fade_step          ; 6:AF41 ld a,(g_ending_fade_step)          0 = 준비, 1 = 진행 중
    dec a                           ; 6:AF44 dec a
    beq z_b06_L_AF5E_x              ; 6:AF45 jr z,b06_L_AF5E                    준비가 끝났으면 진행
    ldx zH1                         ; 6:AF47 push hl
    phx
    ldx zL1
    phx
    jsr q_palette_fade_begin        ; 6:AF48 call palette_fade_begin            현재 팔레트를 읽고 카운터를 80h로
    plx                             ; 6:AF4B pop hl
    stx zL1
    plx
    stx zH1
    lda g_ending_fade_in            ; 6:AF4C ld a,(g_ending_fade_in)
                                    ; 6:AF4F and a
    beq z_b06_L_AF55_x              ; 6:AF50 jr z,b06_L_AF55                    어두워지는 쪽은 목표가 필요 없다
    jsr z_palette_fade_set_target_x ; 6:AF52 call palette_fade_set_target       HL의 32바이트를 목표 팔레트로

; z_b06_L_AF55_x = 원본 6:AF55 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_b06_L_AF55_x:
    cla                             ; 6:AF55 xor a
    sta g_ending_fade_done          ; 6:AF56 ld (g_ending_fade_done),a          아직 끝나지 않음
    ldx #<g_ending_fade_step        ; 6:AF59 ld hl,g_ending_fade_step
    stx zL1
    ldx #>g_ending_fade_step
    stx zH1
    lda (zHL1)                      ; 6:AF5C inc (hl)                           준비에서 진행으로
    inc a
    sta (zHL1)
    rts                             ; 6:AF5D ret

; z_b06_L_AF5E_x = 원본 6:AF5E (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_b06_L_AF5E_x:
    lda g_ending_fade_in            ; 6:AF5E ld a,(g_ending_fade_in)
                                    ; 6:AF61 and a
    bne z_b06_L_AF74_x              ; 6:AF62 jr nz,b06_L_AF74                   1이면 밝아지는 쪽
    jsr z_palette_fade_out_2_entries_x ; 6:AF64 call palette_fade_out_2_entries    2색을 검은색 쪽으로 한 단계
    beq r6_AF67_2                   ; 6:AF67 ret nz                             카운터가 남아 있음
    rts
r6_AF67_2:

; z_b06_L_AF68_x = 원본 6:AF68 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_b06_L_AF68_x:
    cla                             ; 6:AF68 xor a
    sta g_ending_fade_in            ; 6:AF69 ld (g_ending_fade_in),a            다음 페이드의 기본은 어두워지는 쪽
    sta g_ending_fade_step          ; 6:AF6C ld (g_ending_fade_step),a          다음에는 준비부터
    inc a                           ; 6:AF6F inc a
    sta g_ending_fade_done          ; 6:AF70 ld (g_ending_fade_done),a          완료
    rts                             ; 6:AF73 ret

; z_b06_L_AF74_x = 원본 6:AF74 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_b06_L_AF74_x:
    jsr z_palette_fade_in_2_entries_x ; 6:AF74 call palette_fade_in_2_entries     2색을 목표 쪽으로 한 단계
    beq r6_AF77_2                   ; 6:AF77 ret nz                             카운터가 남아 있음
    rts
r6_AF77_2:
    bra z_b06_L_AF68_x              ; 6:AF78 jr b06_L_AF68

; ---- ending_clear_type31_33_sprite_base   원본 6:AF96  (원본 파일 CF96h)
; 엔딩 객체 타입 31h~33h의 스프라이트 패턴 시작 번호를 0으로 한다. 파괴: AF, B, HL.
z_ending_clear_type31_33_sprite_base:
    lda #$31                        ; 6:AF96 ld a,031h                          타입 31h부터
    ldx #<g_type_sprite_base        ; 6:AF98 ld hl,g_type_sprite_base
    stx zL0
    ldx #>g_type_sprite_base
    stx zH0
    jsr z_add_hl_a                  ; 6:AF9B call add_hl_a                      HL = CF00h + 31h 칸
    ldx #$03                        ; 6:AF9E ld b,003h                          타입 31h, 32h, 33h
    stx zB0
    cla                             ; 6:AFA0 xor a
z_b06_L_AFA1:
    sta (zHL0)                      ; 6:AFA1 ld (hl),a
    inc zL0                         ; 6:AFA2 inc hl
    bne m6_AFA2
    inc zH0
m6_AFA2:
    dec zB0                         ; 6:AFA3 djnz b06_L_AFA1
    bne z_b06_L_AFA1
    rts                             ; 6:AFA5 ret

; ---- ending_clear_map_ring   원본 6:AFA6  (원본 파일 CFA6h)
; 배경 링 버퍼 400h바이트(32x32타일)를 0으로 채운다.
z_ending_clear_map_ring:
    ldx #<g_map_ring                ; 6:AFA6 ld hl,g_map_ring
    stx zL0
    ldx #>g_map_ring
    stx zH0
    ldx #<$03FF                     ; 6:AFA9 ld bc,003ffh                       길이 - 1
    stx zC0
    ldx #>$03FF
    stx zB0
    jmp z_mem_clear_bc_plus_1       ; 6:AFAC jp mem_clear_bc_plus_1

; z_ending_clear_map_ring_x = 원본 6:AFA6 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_ending_clear_map_ring_x:
    ldx #<g_map_ring                ; 6:AFA6 ld hl,g_map_ring
    stx zL1
    ldx #>g_map_ring
    stx zH1
    ldx #<$03FF                     ; 6:AFA9 ld bc,003ffh                       길이 - 1
    stx zC1
    ldx #>$03FF
    stx zB1
    jmp z_mem_clear_bc_plus_1_x     ; 6:AFAC jp mem_clear_bc_plus_1

; ---- ending_put_tile_strip_32x3   원본 6:AFAF  (원본 파일 CFAFh)
; 비행 장면의 띠 그림 32열 x 3행을 링 버퍼에 놓는다.
z_ending_put_tile_strip_32x3:
    ldx #<(d_tilemap_ending_A96B)   ; 6:AFAF ld hl,tilemap_ending_A96B
    stx zL0
    ldx #>(d_tilemap_ending_A96B)
    stx zH0
    ldx #<$2003                     ; 6:AFB2 ld bc,02003h                       32열 x 3행
    stx zC0
    ldx #>$2003
    stx zB0
    ldx #<$00BC                     ; 6:AFB5 ld de,000bch                       놓을 자리 x=0, y=BCh
    stx zE0
    stz zD0
    bra z_b06_L_AFC3                ; 6:AFB8 jr b06_L_AFC3
z_b06_L_AFC3:
    bra z_copy_tile_rect_to_ring    ; 6:AFC3 jp copy_tile_rect_to_ring          화면 좌표를 링 버퍼 주소로 바꿔 복사

; ---- copy_tile_rect_to_ring   원본 0:51C2  (원본 파일 11C2h)
; 타일 번호 사각형을 배경 지도 링 버퍼(g_map_ring)에 복사한다. 화면에는 그리지 않는다.
; 입력: HL = 타일 번호들, B = 가로 칸, C = 세로 칸, D = 화면 x, E = 화면 y(픽셀)
; 뱅크 6의 엔딩(AFC3h)이 점프해 온다.
z_copy_tile_rect_to_ring:
    ldx zH0                         ; 0:51C2 push hl                            원본 주소는 51CFh에서 DE로 꺼냄
    phx
    ldx zL0
    phx
    jsr z_screen_to_ring_addr       ; 0:51C3 call screen_to_ring_addr           HL = E000h + ((y + 스크롤) / 8) * 32 + x / 8
    jmp z_L_51CF                    ; 0:51C6 jr L_51CF                          복사 부분은 아래 루틴과 공통

; ---- ending_put_tile_block_16x14   원본 6:AFBA  (원본 파일 CFBAh)
; 둘째 장면의 그림 16열 x 14행을 링 버퍼에 놓는다.
z_ending_put_tile_block_16x14:
    ldx #<(d_tilemap_ending_A88B)   ; 6:AFBA ld hl,tilemap_ending_A88B
    stx zL0
    ldx #>(d_tilemap_ending_A88B)
    stx zH0
    ldx #<$100E                     ; 6:AFBD ld bc,0100eh                       16열 x 14행
    stx zC0
    ldx #>$100E
    stx zB0
    ldx #<$4010                     ; 6:AFC0 ld de,04010h                       놓을 자리 x=40h, y=10h
    stx zE0
    ldx #>$4010
    stx zD0
    bra z_b06_L_AFC3

; z_ending_put_tile_block_16x14_x = 원본 6:AFBA (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_ending_put_tile_block_16x14_x:
    ldx #<(d_tilemap_ending_A88B)   ; 6:AFBA ld hl,tilemap_ending_A88B
    stx zL1
    ldx #>(d_tilemap_ending_A88B)
    stx zH1
    ldx #<$100E                     ; 6:AFBD ld bc,0100eh                       16열 x 14행
    stx zC1
    ldx #>$100E
    stx zB1
    ldx #<$4010                     ; 6:AFC0 ld de,04010h                       놓을 자리 x=40h, y=10h
    stx zE1
    ldx #>$4010
    stx zD1
    bra z_copy_tile_rect_to_ring_x  ; 6:AFC3 jp copy_tile_rect_to_ring          화면 좌표를 링 버퍼 주소로 바꿔 복사

; z_copy_tile_rect_to_ring_x = 원본 0:51C2 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_copy_tile_rect_to_ring_x:
    ldx zH1                         ; 0:51C2 push hl                            원본 주소는 51CFh에서 DE로 꺼냄
    phx
    ldx zL1
    phx
    jsr z_screen_to_ring_addr_x     ; 0:51C3 call screen_to_ring_addr           HL = E000h + ((y + 스크롤) / 8) * 32 + x / 8
    bra z_L_51CF_x                  ; 0:51C6 jr L_51CF                          복사 부분은 아래 루틴과 공통

; z_L_51CF_x = 원본 0:51CF (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_51CF_x:
    plx                             ; 0:51CF pop de                             DE = 원본
    stx zE1
    plx
    stx zD1
    sta zA2                         ; 0:51D0 ex af,af'
    lda zB1                         ; 0:51D1 ld a,b
    ldx zA2                         ; 0:51D2 ex af,af'                          A' = 가로 칸 수 (행마다 다시 씀)
    sta zA2
    txa

; z_L_51D3_x = 원본 0:51D3 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_51D3_x:
    ldx zA2                         ; 0:51D3 ex af,af'
    sta zA2
    txa
    sta zB1                         ; 0:51D4 ld b,a                             B = 이번 행의 칸 수
    sta zA2                         ; 0:51D5 ex af,af'
    ldx zH1                         ; 0:51D6 push hl                            행의 시작 주소 보관
    phx
    ldx zL1
    phx

; z_L_51D7_x = 원본 0:51D7 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_51D7_x:
    lda (zDE1)                      ; 0:51D7 ld a,(de)                          타일 번호 하나 복사
    sta (zHL1)                      ; 0:51D8 ld (hl),a
    inc zL1                         ; 0:51D9 inc hl
    bne m0_51D9_2
    inc zH1
m0_51D9_2:
    inc zE1                         ; 0:51DA inc de
    bne m0_51DA_2
    inc zD1
m0_51DA_2:
    dec zB1                         ; 0:51DB djnz L_51D7                        한 행의 칸 수만큼 반복
    bne z_L_51D7_x
    plx                             ; 0:51DD pop hl
    stx zL1
    plx
    stx zH1
    ldx zD1                         ; 0:51DE push de
    phx
    ldx zE1
    phx
    ldx #<$0020                     ; 0:51DF ld de,00020h                       버퍼 한 행은 32칸
    stx zE1
    stz zD1
    clc                             ; 0:51E2 add hl,de                          다음 행의 같은 열
    sax
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
    sax
    plx                             ; 0:51E3 pop de
    stx zE1
    plx
    stx zD1
    rmb2 zH1                        ; 0:51E4 res 2,h                            1KB 경계를 넘으면 앞으로 되감음
    dec zC1                         ; 0:51E6 dec c                              남은 세로 칸 수
    bne z_L_51D3_x                  ; 0:51E7 jr nz,L_51D3                       행이 남았으면 다음 행
    rts                             ; 0:51E9 ret

; ---- script_timer_step_next_entry   원본 6:AFC6  (원본 파일 CFC6h)
; 대본 타이머를 1 줄이고, 0이 되면 표에서 다음 항목을 읽는다.
; 입력: HL = 남은 틱, A = 항목 번호, DE = 표. 항목: {명령, 인자, 다음 항목까지의 틱(워드)}.
; 출력: 대기 중이면 NZ, HL = 남은 틱. 0이 되면 Z, A = 명령, B = 인자, HL = 새 틱 수.
; 파괴: DE, 보조 AF. 호출: ending_flight_update. 인자 B는 호출한 쪽에서 쓰지 않는다.
z_script_timer_step_next_entry:
    sta zA2                         ; 6:AFC6 ex af,af'                          항목 번호를 보관
    ldx zL0                         ; 6:AFC7 dec hl
    bne m6_AFC7
    dec zH0
m6_AFC7:
    dec zL0
    lda zH0                         ; 6:AFC8 ld a,h                             16비트 값이 0인지
    ora zL0                         ; 6:AFC9 or l
    beq r6_AFCA                     ; 6:AFCA ret nz                             아직 대기 중 (NZ)
    rts
r6_AFCA:
    ldx zA2                         ; 6:AFCB ex af,af'                          항목 번호를 되찾는다
    sta zA2
    txa
    asl a                           ; 6:AFCC add a,a
    asl a                           ; 6:AFCD add a,a                            항목당 4바이트
    sta zL0                         ; 6:AFCE ld l,a
    stz zH0                         ; 6:AFCF ld h,000h
    clc                             ; 6:AFD1 add hl,de
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    lda (zHL0)                      ; 6:AFD2 ld a,(hl)                          +0 명령
    inc zL0                         ; 6:AFD3 inc hl
    bne m6_AFD3
    inc zH0
m6_AFD3:
                                    ; 6:AFD4 ld b,(hl)                          +1 인자
    inc zL0                         ; 6:AFD5 inc hl
    bne m6_AFD5
    inc zH0
m6_AFD5:
    sax                             ; 6:AFD6 ld e,(hl)                          +2 다음 항목까지의 틱 (워드)
    lda (zHL0)
    sta zE0
    sax
    inc zL0                         ; 6:AFD7 inc hl
    bne m6_AFD7
    inc zH0
m6_AFD7:
    sax                             ; 6:AFD8 ld d,(hl)
    lda (zHL0)
    sta zD0
    sax
    ldx zE0                         ; 6:AFD9 ex de,hl                           HL = 새 틱 수
    stx zL0
    ldx zD0
    stx zH0
; [이식] cp a는 A를 바꾸지 않고 Z만 세운다. 변환기가 플래그를 확실히 만들도록 풀어 썼다.
;        원본 6:AFDA~AFDA: cp a
    ldx zH0                         ; 6:AFDA push hl
    phx
    ldx zL0
    phx
    sta zH0                         ; 6:AFDA ld h,a
    lda #$00                        ; 6:AFDA xor a
    php                             ; 6:AFDA ld a,h
    lda zH0
    plp
    php                             ; 6:AFDA pop hl
    ply
    plx
    stx zL0
    plx
    stx zH0
    phy
    plp
    rts                             ; 6:AFDB ret

; ---- ending_copy_32x32_block_to_screen   원본 6:AFF6  (원본 파일 CFF6h)
; 페이지 1의 (E0h, 90h)에 있는 32x32픽셀 글자 「完」을 화면 (70h, 90h)에 복사한다.
; 스크롤이 0일 때 부르므로 스크롤 보정이 없다. 호출: ending_st11_fade_in_draw_block.
z_ending_copy_32x32_block_to_screen:
    ldx #<$7090                     ; 6:AFF6 ld de,07090h                       대상 x=70h, y=90h
    stx zE0
    ldx #>$7090
    stx zD0
    ldx #<$E090                     ; 6:AFF9 ld hl,0e090h                       원본 x=E0h, y=90h
    stx zL0
    ldx #>$E090
    stx zH0
    ldx #<$2020                     ; 6:AFFC ld bc,02020h                       32 x 32픽셀
    stx zC0
    ldx #>$2020
    stx zB0
    lda #$01                        ; 6:AFFF ld a,001h                          원본 페이지 1, 대상 페이지 0
    jmp q_vdp_copy_rect             ; 6:B001 jp vdp_copy_rect

; ---- ending_scroll_by_object_speed   원본 6:B004  (원본 파일 D004h)
; 비행 장면의 배경을 g_ending_obj1의 속도만큼 아래로 내린다. 32픽셀을 움직이면 멈춘다.
; 화면 아래로 빠져나간 줄을 지워, 위쪽으로 돌아 나올 때 빈 줄이 되게 한다.
; 출력: g_scroll_fine, g_flight_scroll_stop. 호출: ending_flight_update.
z_ending_scroll_by_object_speed:
    lda g_flight_scroll_stop        ; 6:B004 ld a,(g_flight_scroll_stop)
                                    ; 6:B007 and a                              1이면 이미 다 움직였다
    beq r6_B008                     ; 6:B008 ret nz
    rts
r6_B008:
    ldx g_scroll_fine               ; 6:B009 ld hl,(g_scroll_fine)
    stx zL0
    ldx g_scroll_fine+1
    stx zH0
    ldx g_ending_obj1+7             ; 6:B00C ld de,(0ce87h)                     g_ending_obj1 +7/+8: 속도 (8.8)
    stx zE0
    ldx g_ending_obj1+7+1
    stx zD0
                                    ; 6:B010 and a
    sec                             ; 6:B011 sbc hl,de                          스크롤 값이 줄면 그림이 아래로 내려간다
    lda zL0
    sbc zE0
    sta zL0
    lda zH0
    sbc zD0
    sta zH0
    ldx zL0                         ; 6:B013 ld (g_scroll_fine),hl
    stx g_scroll_fine
    ldx zH0
    stx g_scroll_fine+1
    lda g_ending_obj1+24            ; 6:B016 ld a,(0ce98h)                      g_ending_obj1 +18h: 움직인 거리의 정수부
    sec                             ; 6:B019 sub 020h                           32픽셀을 넘었는지
    sbc #$20
    bcc z_b06_L_B022                ; 6:B01B jr c,b06_L_B022                    아직이면 계속
    lda #$01                        ; 6:B01D ld a,001h
    sta g_flight_scroll_stop        ; 6:B01F ld (g_flight_scroll_stop),a        다음 틱부터 스크롤 정지

; 빠져나간 두 줄을 지운다.
z_b06_L_B022:
    ldx #<$00D5                     ; 6:B022 ld hl,000d5h                       x=0, y=D5h (보이는 화면 바로 아래)
    stx zL0
    stz zH0
    ldx #<$0002                     ; 6:B025 ld bc,00002h                       폭 256(0), 높이 2
    stx zC0
    stz zB0
    cla                             ; 6:B028 ld a,000h                          색 0으로 지운다
    jmp z_fill_rect_scrolled        ; 6:B02A jp fill_rect_scrolled

; ---- ending_fade_out_color12   원본 6:B02D  (원본 파일 D02Dh)
; 글자 색(팔레트 12)을 2틱마다 한 단계 어둡게 한다.
; 출력: Z = 정한 횟수를 다 바꿈, NZ = 진행 중이거나 쉬는 틱. 호출: ending_st7_page_text.
z_ending_fade_out_color12:
    lda g_play_frame_counter        ; 6:B02D ld a,(g_play_frame_counter)
    and #$01                        ; 6:B030 and 001h                           짝수 틱에만 바꾼다
    beq r6_B032                     ; 6:B032 ret nz                             쉬는 틱 (NZ)
    rts
r6_B032:
    ldx #<g_ending_color12          ; 6:B033 ld hl,g_ending_color12             색 12의 현재값 2바이트
    stx zL0
    ldx #>g_ending_color12
    stx zH0
    ldx #$0C                        ; 6:B036 ld c,00ch                          팔레트 번호 12
    stx zC0
    jsr z_palette_color_step_darker ; 6:B038 call palette_color_step_darker
    ldx #<g_ending_color_count      ; 6:B03B ld hl,g_ending_color_count
    stx zL0
    ldx #>g_ending_color_count
    stx zH0
    lda (zHL0)                      ; 6:B03E dec (hl)                           남은 횟수가 0이면 Z
    dec a
    sta (zHL0)
    rts                             ; 6:B03F ret

; z_ending_fade_out_color12_x = 원본 6:B02D (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_ending_fade_out_color12_x:
    lda g_play_frame_counter        ; 6:B02D ld a,(g_play_frame_counter)
    and #$01                        ; 6:B030 and 001h                           짝수 틱에만 바꾼다
    beq r6_B032_2                   ; 6:B032 ret nz                             쉬는 틱 (NZ)
    rts
r6_B032_2:
    ldx #<g_ending_color12          ; 6:B033 ld hl,g_ending_color12             색 12의 현재값 2바이트
    stx zL1
    ldx #>g_ending_color12
    stx zH1
    ldx #$0C                        ; 6:B036 ld c,00ch                          팔레트 번호 12
    stx zC1
    jsr z_palette_color_step_darker_x ; 6:B038 call palette_color_step_darker
    ldx #<g_ending_color_count      ; 6:B03B ld hl,g_ending_color_count
    stx zL1
    ldx #>g_ending_color_count
    stx zH1
    lda (zHL1)                      ; 6:B03E dec (hl)                           남은 횟수가 0이면 Z
    dec a
    sta (zHL1)
    rts                             ; 6:B03F ret

; ---- palette_color_step_darker   원본 6:B040  (원본 파일 D040h)
; 팔레트 색 하나를 빨강·파랑·초록 모두 1씩 어둡게 하고 VDP에 쓴다. 0에서 멈춘다.
; 입력: HL = 색값 2바이트(첫 바이트 = 빨강·파랑, 둘째 = 초록), C = 팔레트 번호.
; 파괴: AF, DE, HL. 끝에서 palette_set으로 점프한다.
z_palette_color_step_darker:
    lda (zHL0)                      ; 6:B040 ld a,(hl)
    and #$F0                        ; 6:B041 and 0f0h                           빨강
    beq z_b06_L_B047                ; 6:B043 jr z,b06_L_B047                    이미 0
    sec                             ; 6:B045 sub 010h                           빨강 1 감소
    sbc #$10
z_b06_L_B047:
    sta zD0                         ; 6:B047 ld d,a                             바뀐 빨강을 보관
    lda (zHL0)                      ; 6:B048 ld a,(hl)
    and #$0F                        ; 6:B049 and 00fh                           파랑
    beq z_b06_L_B04E                ; 6:B04B jr z,b06_L_B04E                    이미 0
    dec a                           ; 6:B04D dec a                              파랑 1 감소
z_b06_L_B04E:
    ora zD0                         ; 6:B04E or d                               빨강과 파랑을 합친다
    sta (zHL0)                      ; 6:B04F ld (hl),a
    sta zD0                         ; 6:B050 ld d,a                             palette_set의 빨강·파랑
    inc zL0                         ; 6:B051 inc hl
    bne m6_B051
    inc zH0
m6_B051:
    lda (zHL0)                      ; 6:B052 ld a,(hl)
    and #$0F                        ; 6:B053 and 00fh                           초록
    beq z_b06_L_B058                ; 6:B055 jr z,b06_L_B058                    이미 0
    dec a                           ; 6:B057 dec a                              초록 1 감소
z_b06_L_B058:
    sta (zHL0)                      ; 6:B058 ld (hl),a
    sta zE0                         ; 6:B059 ld e,a                             palette_set의 초록
    lda zC0                         ; 6:B05A ld a,c                             팔레트 번호
    jmp palette_set                 ; 6:B05B jp palette_set

; z_palette_color_step_darker_x = 원본 6:B040 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_palette_color_step_darker_x:
    lda (zHL1)                      ; 6:B040 ld a,(hl)
    and #$F0                        ; 6:B041 and 0f0h                           빨강
    beq z_b06_L_B047_x              ; 6:B043 jr z,b06_L_B047                    이미 0
    sec                             ; 6:B045 sub 010h                           빨강 1 감소
    sbc #$10

; z_b06_L_B047_x = 원본 6:B047 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_b06_L_B047_x:
    sta zD1                         ; 6:B047 ld d,a                             바뀐 빨강을 보관
    lda (zHL1)                      ; 6:B048 ld a,(hl)
    and #$0F                        ; 6:B049 and 00fh                           파랑
    beq z_b06_L_B04E_x              ; 6:B04B jr z,b06_L_B04E                    이미 0
    dec a                           ; 6:B04D dec a                              파랑 1 감소

; z_b06_L_B04E_x = 원본 6:B04E (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_b06_L_B04E_x:
    ora zD1                         ; 6:B04E or d                               빨강과 파랑을 합친다
    sta (zHL1)                      ; 6:B04F ld (hl),a
    sta zD1                         ; 6:B050 ld d,a                             palette_set의 빨강·파랑
    inc zL1                         ; 6:B051 inc hl
    bne m6_B051_2
    inc zH1
m6_B051_2:
    lda (zHL1)                      ; 6:B052 ld a,(hl)
    and #$0F                        ; 6:B053 and 00fh                           초록
    beq z_b06_L_B058_x              ; 6:B055 jr z,b06_L_B058                    이미 0
    dec a                           ; 6:B057 dec a                              초록 1 감소

; z_b06_L_B058_x = 원본 6:B058 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_b06_L_B058_x:
    sta (zHL1)                      ; 6:B058 ld (hl),a
    sta zE1                         ; 6:B059 ld e,a                             palette_set의 초록
    lda zC1                         ; 6:B05A ld a,c                             팔레트 번호
    jmp palette_set                 ; 6:B05B jp palette_set

; ---- ending_fade_in_color12   원본 6:B05E  (원본 파일 D05Eh)
; 글자 색(팔레트 12)을 2틱마다 한 단계 밝게 한다. 상한은 빨강·파랑·초록 모두 7.
; 출력: Z = 정한 횟수를 다 바꿈, NZ = 진행 중이거나 쉬는 틱. 호출: ending_st7_page_text.
z_ending_fade_in_color12:
    lda g_play_frame_counter        ; 6:B05E ld a,(g_play_frame_counter)
    and #$01                        ; 6:B061 and 001h                           짝수 틱에만 바꾼다
    beq r6_B063                     ; 6:B063 ret nz                             쉬는 틱 (NZ)
    rts
r6_B063:
    ldx #<g_ending_color12          ; 6:B064 ld hl,g_ending_color12             색 12의 현재값 2바이트
    stx zL0
    ldx #>g_ending_color12
    stx zH0
    ldx #<$070C                     ; 6:B067 ld bc,0070ch                       B = 빨강 상한 7, C = 팔레트 12
    stx zC0
    ldx #>$070C
    stx zB0
                                    ; 6:B06A exx
    ldx #<$0707                     ; 6:B06B ld bc,00707h                       B' = 파랑 상한, C' = 초록 상한
    stx zC1
    ldx #>$0707
    stx zB1
                                    ; 6:B06E exx
    jsr z_palette_color_step_brighter ; 6:B06F call palette_color_step_brighter
    ldx #<g_ending_color_count      ; 6:B072 ld hl,g_ending_color_count
    stx zL0
    ldx #>g_ending_color_count
    stx zH0
    lda (zHL0)                      ; 6:B075 dec (hl)                           남은 횟수가 0이면 Z
    dec a
    sta (zHL0)
    rts                             ; 6:B076 ret

; z_ending_fade_in_color12_x = 원본 6:B05E (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_ending_fade_in_color12_x:
    lda g_play_frame_counter        ; 6:B05E ld a,(g_play_frame_counter)
    and #$01                        ; 6:B061 and 001h                           짝수 틱에만 바꾼다
    beq r6_B063_2                   ; 6:B063 ret nz                             쉬는 틱 (NZ)
    rts
r6_B063_2:
    ldx #<g_ending_color12          ; 6:B064 ld hl,g_ending_color12             색 12의 현재값 2바이트
    stx zL1
    ldx #>g_ending_color12
    stx zH1
    ldx #<$070C                     ; 6:B067 ld bc,0070ch                       B = 빨강 상한 7, C = 팔레트 12
    stx zC1
    ldx #>$070C
    stx zB1
                                    ; 6:B06A exx
    ldx #<$0707                     ; 6:B06B ld bc,00707h                       B' = 파랑 상한, C' = 초록 상한
    stx zC0
    ldx #>$0707
    stx zB0
                                    ; 6:B06E exx
    jsr z_palette_color_step_brighter_x ; 6:B06F call palette_color_step_brighter
    ldx #<g_ending_color_count      ; 6:B072 ld hl,g_ending_color_count
    stx zL1
    ldx #>g_ending_color_count
    stx zH1
    lda (zHL1)                      ; 6:B075 dec (hl)                           남은 횟수가 0이면 Z
    dec a
    sta (zHL1)
    rts                             ; 6:B076 ret

; ---- palette_color_step_brighter   원본 6:B077  (원본 파일 D077h)
; 팔레트 색 하나를 1씩 밝게 하고 VDP에 쓴다.
; 입력: HL = 색값 2바이트, B = 빨강 상한, B' = 파랑 상한, C' = 초록 상한, C = 팔레트 번호.
; 버그: 빨강은 상위 4비트인데 상한 07h와 그대로 비교해 같아질 수 없다. 제대로 하려면 70h여야 한다.
; 여기서는 0에서 7번만 올리므로 70h에서 끝나 결과에는 문제가 없다. 파괴: AF, B, DE, HL.
z_palette_color_step_brighter:
    lda (zHL0)                      ; 6:B077 ld a,(hl)
    and #$F0                        ; 6:B078 and 0f0h                           빨강 (상위 4비트)
    cmp zB0                         ; 6:B07A cp b                               07h와는 같아질 수 없는 비교
    beq z_b06_L_B07F                ; 6:B07B jr z,b06_L_B07F
    clc                             ; 6:B07D add a,010h                         빨강 1 증가
    adc #$10
z_b06_L_B07F:
    sta zD0                         ; 6:B07F ld d,a                             바뀐 빨강을 보관
                                    ; 6:B080 exx
    lda zB1                         ; 6:B081 ld a,b                             파랑 상한
                                    ; 6:B082 exx
    sta zB0                         ; 6:B083 ld b,a                             비교용 B로 옮긴다
    lda (zHL0)                      ; 6:B084 ld a,(hl)
    and #$0F                        ; 6:B085 and 00fh                           파랑
    cmp zB0                         ; 6:B087 cp b                               상한이면 그대로
    beq z_b06_L_B08B                ; 6:B088 jr z,b06_L_B08B
    inc a                           ; 6:B08A inc a                              파랑 1 증가
z_b06_L_B08B:
    ora zD0                         ; 6:B08B or d                               빨강과 파랑을 합친다
    sta (zHL0)                      ; 6:B08C ld (hl),a
    sta zD0                         ; 6:B08D ld d,a                             palette_set의 빨강·파랑
                                    ; 6:B08E exx
    lda zC1                         ; 6:B08F ld a,c                             초록 상한
                                    ; 6:B090 exx
    sta zB0                         ; 6:B091 ld b,a
    inc zL0                         ; 6:B092 inc hl
    bne m6_B092
    inc zH0
m6_B092:
    lda (zHL0)                      ; 6:B093 ld a,(hl)
    and #$0F                        ; 6:B094 and 00fh                           초록
    cmp zB0                         ; 6:B096 cp b                               상한이면 그대로
    beq z_b06_L_B09A                ; 6:B097 jr z,b06_L_B09A
    inc a                           ; 6:B099 inc a                              초록 1 증가
z_b06_L_B09A:
    sta (zHL0)                      ; 6:B09A ld (hl),a
    sta zE0                         ; 6:B09B ld e,a                             palette_set의 초록
    lda zC0                         ; 6:B09C ld a,c                             팔레트 번호
    jmp palette_set                 ; 6:B09D jp palette_set

; z_palette_color_step_brighter_x = 원본 6:B077 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_palette_color_step_brighter_x:
    lda (zHL1)                      ; 6:B077 ld a,(hl)
    and #$F0                        ; 6:B078 and 0f0h                           빨강 (상위 4비트)
    cmp zB1                         ; 6:B07A cp b                               07h와는 같아질 수 없는 비교
    beq z_b06_L_B07F_x              ; 6:B07B jr z,b06_L_B07F
    clc                             ; 6:B07D add a,010h                         빨강 1 증가
    adc #$10

; z_b06_L_B07F_x = 원본 6:B07F (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_b06_L_B07F_x:
    sta zD1                         ; 6:B07F ld d,a                             바뀐 빨강을 보관
                                    ; 6:B080 exx
    lda zB0                         ; 6:B081 ld a,b                             파랑 상한
                                    ; 6:B082 exx
    sta zB1                         ; 6:B083 ld b,a                             비교용 B로 옮긴다
    lda (zHL1)                      ; 6:B084 ld a,(hl)
    and #$0F                        ; 6:B085 and 00fh                           파랑
    cmp zB1                         ; 6:B087 cp b                               상한이면 그대로
    beq z_b06_L_B08B_x              ; 6:B088 jr z,b06_L_B08B
    inc a                           ; 6:B08A inc a                              파랑 1 증가

; z_b06_L_B08B_x = 원본 6:B08B (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_b06_L_B08B_x:
    ora zD1                         ; 6:B08B or d                               빨강과 파랑을 합친다
    sta (zHL1)                      ; 6:B08C ld (hl),a
    sta zD1                         ; 6:B08D ld d,a                             palette_set의 빨강·파랑
                                    ; 6:B08E exx
    lda zC0                         ; 6:B08F ld a,c                             초록 상한
                                    ; 6:B090 exx
    sta zB1                         ; 6:B091 ld b,a
    inc zL1                         ; 6:B092 inc hl
    bne m6_B092_2
    inc zH1
m6_B092_2:
    lda (zHL1)                      ; 6:B093 ld a,(hl)
    and #$0F                        ; 6:B094 and 00fh                           초록
    cmp zB1                         ; 6:B096 cp b                               상한이면 그대로
    beq z_b06_L_B09A_x              ; 6:B097 jr z,b06_L_B09A
    inc a                           ; 6:B099 inc a                              초록 1 증가

; z_b06_L_B09A_x = 원본 6:B09A (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_b06_L_B09A_x:
    sta (zHL1)                      ; 6:B09A ld (hl),a
    sta zE1                         ; 6:B09B ld e,a                             palette_set의 초록
    lda zC1                         ; 6:B09C ld a,c                             팔레트 번호
    jmp palette_set                 ; 6:B09D jp palette_set

; ---- ending_spawn_hero   원본 6:B0F8  (원본 파일 D0F8h)
; 비행 장면의 주인공(객체 A 타입 31h)을 만든다. 배열을 지운 직후라 항상 0번 칸이다.
z_ending_spawn_hero:
    ldx #<$80DC                     ; 6:B0F8 ld de,080dch                       x=80h, y=DCh (y는 objA_init_31이 CCh로 바꾼다)
    stx zE0
    ldx #>$80DC
    stx zD0
    ldx #$31                        ; 6:B0FB ld c,031h                          타입 31h
    stx zC0
    jmp z_object_a_alloc            ; 6:B0FD jp object_a_alloc

; ---- ending_spawn_stars   원본 6:B100  (원본 파일 D100h)
; 비행 장면의 별(객체 A 타입 32h) 8개를 표의 자리에 만든다. 파괴: AF, BC, DE, HL, IX.
z_ending_spawn_stars:
    ldx #$08                        ; 6:B100 ld b,008h
    stx zB0
    ldx #$32                        ; 6:B102 ld c,032h                          타입 32h
    stx zC0
    ldx #<(d_tbl_ending_star_init)  ; 6:B104 ld hl,tbl_ending_star_init         별의 위치표
    stx zL0
    ldx #>(d_tbl_ending_star_init)
    stx zH0
z_b06_L_B107:
    lda (zHL0)                      ; 6:B107 ld e,(hl)                          E = 처음 y
    sta zE0
    inc zL0                         ; 6:B108 inc hl
    bne m6_B108
    inc zH0
m6_B108:
    lda (zHL0)                      ; 6:B109 ld d,(hl)                          D = 처음 x
    sta zD0
    inc zL0                         ; 6:B10A inc hl
    bne m6_B10A
    inc zH0
m6_B10A:
    ldx zB0                         ; 6:B10B push bc
    phx
    ldx zC0
    phx
    ldx zH0                         ; 6:B10C push hl
    phx
    ldx zL0
    phx
    jsr z_object_a_alloc            ; 6:B10D call object_a_alloc                빈 칸에 만들고 초기화 루틴까지 부른다
    plx                             ; 6:B110 pop hl
    stx zL0
    plx
    stx zH0
    plx                             ; 6:B111 pop bc
    stx zC0
    plx
    stx zB0
    dec zB0                         ; 6:B112 djnz b06_L_B107
    bne z_b06_L_B107
    rts                             ; 6:B114 ret

; ---- sub24_c_de_minus_shadow   원본 6:B165  (원본 파일 D165h)
; 24비트 뺄셈: C:DE = C:DE - C':DE'. 파괴: AF, HL. 보조 레지스터는 그대로다.
z_sub24_c_de_minus_shadow:
    ldx zE0                         ; 6:B165 ex de,hl                           HL = 빼일 값의 하위 16비트
    stx zL0
    ldx zD0
    stx zH0
                                    ; 6:B166 exx
    ldx zD1                         ; 6:B167 push de                            DE'를 가져온다
    phx
    ldx zE1
    phx
                                    ; 6:B168 exx
    plx                             ; 6:B169 pop de
    stx zE0
    plx
    stx zD0
                                    ; 6:B16A and a
    sec                             ; 6:B16B sbc hl,de                          하위 16비트를 뺀다
    lda zL0
    sbc zE0
    sta zL0
    lda zH0
    sbc zD0
    sta zH0
    lda zC0                         ; 6:B16D ld a,c
                                    ; 6:B16E exx
    sbc zC1                         ; 6:B16F sbc a,c                            최상위 바이트는 빌림까지 함께 뺀다
                                    ; 6:B170 exx
    ldx zL0                         ; 6:B171 ex de,hl                           결과의 하위 16비트를 DE로
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
    sta zC0                         ; 6:B172 ld c,a
    rts                             ; 6:B173 ret

; ---- scale_de_by_7_8_per_object_slot   원본 6:B199  (원본 파일 D199h)
; DE에서 1/8을 빼는 일을 n번 한다. n = 객체 칸 번호로 정한 0~3.
; 입력: IX = 객체, DE = 속도. 출력: DE = 약 속도 x (7/8)^n. 파괴: AF, HL.
; 마지막 sbc가 밀려난 비트까지 빼므로 1/8은 반올림한 값이다. 호출: objA_upd_32.
z_scale_de_by_7_8_per_object_slot:
    ldx zIX+1                       ; 6:B199 push ix                            객체 주소 = D700h + 80h x 칸 번호
    phx
    ldx zIX
    phx
    plx                             ; 6:B19B pop hl
    stx zL0
    plx
    stx zH0
    asl zL0                         ; 6:B19C add hl,hl                          bit7~8을 상위 바이트로 올린다
    rol zH0
    lda zH0                         ; 6:B19D ld a,h
    and #$03                        ; 6:B19E and 003h                           n = (칸 번호 + 2) & 3
    inc a                           ; 6:B1A0 inc a                              아래에서 먼저 빼는 만큼 1을 더한다
z_b06_L_B1A1:
    dec a                           ; 6:B1A1 dec a
    bne r6_B1A2                     ; 6:B1A2 ret z                              n번을 다 했다
    rts
r6_B1A2:
    ldx zD0                         ; 6:B1A3 push de                            줄이기 전의 속도
    phx
    ldx zE0
    phx
    sax                             ; 6:B1A4 sra d                              부호를 지키며 8로 나눈다
    lda zD0
    asl a
    sax
    ror zD0
    ror zE0                         ; 6:B1A6 rr e
    sax                             ; 6:B1A8 sra d
    lda zD0
    asl a
    sax
    ror zD0
    ror zE0                         ; 6:B1AA rr e
    sax                             ; 6:B1AC sra d
    lda zD0
    asl a
    sax
    ror zD0
    ror zE0                         ; 6:B1AE rr e                               마지막에 밀려난 비트가 carry에 남는다
    plx                             ; 6:B1B0 pop hl                             HL = 줄이기 전의 속도
    stx zL0
    plx
    stx zH0
    bcs n6_B1B1a                    ; 6:B1B1 sbc hl,de                          1/8을 뺀다 (carry가 반올림 역할)
    sec
    bra n6_B1B1b
n6_B1B1a: clc
n6_B1B1b:
    sax
    lda zL0
    sbc zE0
    sta zL0
    lda zH0
    sbc zD0
    sta zH0
    sax
    ldx zL0                         ; 6:B1B3 ex de,hl
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
    bra z_b06_L_B1A1                ; 6:B1B4 jr b06_L_B1A1

; ---- ending_init_objects   원본 6:B1CE  (원본 파일 D1CEh)
; 비행 장면의 타이머, 작업 영역, 객체를 준비한다. 호출: ending_st1_init_flight_objects.
; 작업 영역의 거리와 속도는 state12_ending가 엔딩 영역을 0으로 지울 때 함께 0이 된다.
z_ending_init_objects:
    cla                             ; 6:B1CE xor a
    sta g_flight_index              ; 6:B1CF ld (g_flight_index),a              대본의 항목 0부터
    sta zH0                         ; 6:B1D2 ld h,a
    ldx #$3C                        ; 6:B1D3 ld l,03ch                          첫 항목까지 60틱
    stx zL0
    ldx zL0                         ; 6:B1D5 ld (g_flight_timer),hl
    stx g_flight_timer
    ldx zH0
    stx g_flight_timer+1
    ldx #<g_ending_obj0             ; 6:B1D8 ld hl,g_ending_obj0                주인공 쪽
    stx zL0
    ldx #>g_ending_obj0
    stx zH0
    jsr z_ending_set_obj_field0c_first ; 6:B1DB call ending_set_obj_field0c_first
    ldx #<g_ending_obj1             ; 6:B1DE ld hl,g_ending_obj1                배경 쪽
    stx zL0
    ldx #>g_ending_obj1
    stx zH0
    jsr z_ending_set_obj_field0c_second ; 6:B1E1 call ending_set_obj_field0c_second
    jsr z_enemyA_array_clear        ; 6:B1E4 call enemyA_array_clear            객체 A 10칸을 비운다
    jsr z_spawn_state_clear         ; 6:B1E7 call spawn_state_clear             객체 B와 아이템을 비운다
    jsr z_ending_spawn_hero         ; 6:B1EA call ending_spawn_hero             타입 31h
    jsr z_ending_spawn_stars        ; 6:B1ED call ending_spawn_stars            타입 32h 8개
    rts                             ; 6:B1F0 ret

; ---- ending_set_obj_field0c_first   원본 6:B1F1  (원본 파일 D1F1h)
; 주인공 쪽 작업 영역의 y 가속도(+0Ch 워드)를 0010h로 정한다.
; 입력: HL = 작업 영역. 파괴: AF, DE, HL.
z_ending_set_obj_field0c_first:
    ldx #<$0010                     ; 6:B1F1 ld de,00010h                       틱마다 1/16픽셀씩 빨라진다
    stx zE0
    stz zD0
    bra z_b06_L_B1F9                ; 6:B1F4 jr b06_L_B1F9
z_b06_L_B1F9:
    lda #$0C                        ; 6:B1F9 ld a,00ch                          +0Ch: obj_apply_accel이 +7/+8에 더하는 가속도
    clc                             ; 6:B1FB add a,l
    adc zL0
    sta zL0                         ; 6:B1FC ld l,a
    lda zE0                         ; 6:B1FD ld (hl),e                          가속도 하위 바이트
    sta (zHL0)
    inc zL0                         ; 6:B1FE inc hl
    bne m6_B1FE
    inc zH0
m6_B1FE:
    lda zD0                         ; 6:B1FF ld (hl),d
    sta (zHL0)
    rts                             ; 6:B200 ret

; ---- ending_set_obj_field0c_second   원본 6:B1F6  (원본 파일 D1F6h)
; 배경 쪽 작업 영역의 y 가속도를 정한다. 값이 위와 같아 두 진입점의 동작은 똑같다.
z_ending_set_obj_field0c_second:
    ldx #<$0010                     ; 6:B1F6 ld de,00010h                       틱마다 1/16픽셀씩 빨라진다
    stx zE0
    stz zD0
    bra z_b06_L_B1F9

; ---- ending_flight_update   원본 6:B201  (원본 파일 D201h)
; 비행 장면의 한 틱: 두 작업 영역을 움직이고, 배경을 스크롤하고, 대본을 진행한다.
; 호출: ending_st3_flight. 대본 항목을 실행하면 그 처리기의 ret으로 돌아간다.
z_ending_flight_update:
    jsr z_ending_move_two_objects   ; 6:B201 call ending_move_two_objects       가속과 거리 누적
    jsr z_ending_scroll_by_object_speed ; 6:B204 call ending_scroll_by_object_speed 배경 스크롤
    ldx g_flight_timer              ; 6:B207 ld hl,(g_flight_timer)             남은 틱
    stx zL0
    ldx g_flight_timer+1
    stx zH0
    lda g_flight_index              ; 6:B20A ld a,(g_flight_index)              다음에 실행할 항목 번호
    ldx #<(d_tbl_ending_flight_script) ; 6:B20D ld de,tbl_ending_flight_script
    stx zE0
    ldx #>(d_tbl_ending_flight_script)
    stx zD0
    jsr z_script_timer_step_next_entry ; 6:B210 call script_timer_step_next_entry
    php                             ; 6:B213 ld (g_flight_timer),hl             남은 틱 또는 새 틱 수
    ldx zL0
    stx g_flight_timer
    ldx zH0
    stx g_flight_timer+1
    plp
    beq r6_B216                     ; 6:B216 ret nz                             아직 대기 중
    rts
r6_B216:
    ldx #<g_flight_index            ; 6:B217 ld hl,g_flight_index
    stx zL0
    ldx #>g_flight_index
    stx zH0
    sax                             ; 6:B21A inc (hl)                           다음 항목으로
    lda (zHL0)
    inc a
    sta (zHL0)
    sax
    bra z_b06_L_AFDC                ; 6:B21B jp b06_L_AFDC                      A = 이번 항목의 명령

; 비행 대본의 명령 A를 실행한다. ending_flight_update의 끝에서 점프해 온다.
z_b06_L_AFDC:
    asl a                           ; 6:AFDC call jump_inline_table             바로 뒤 표의 A번째 주소로 점프
    tax
    jmp (t_6_AFDC,x)

; ---- ending_move_two_objects   원본 6:B21E  (원본 파일 D21Eh)
; 두 작업 영역을 차례로 움직인다. 둘째는 아래 루틴으로 이어져 처리한다.
z_ending_move_two_objects:
    ldx #<g_ending_obj0             ; 6:B21E ld ix,g_ending_obj0                주인공 쪽
    stx zIX
    ldx #>g_ending_obj0
    stx zIX+1
    jsr z_ending_obj_move_capped_accel ; 6:B222 call ending_obj_move_capped_accel
    ldx #<g_ending_obj1             ; 6:B225 ld ix,g_ending_obj1                배경 쪽
    stx zIX
    ldx #>g_ending_obj1
    stx zIX+1

; ---- ending_obj_move_capped_accel   원본 6:B229  (원본 파일 D229h)
; 작업 영역 하나의 속도를 거리에 더한다. 가속 중이면 먼저 속도를 올린다.
; 속도가 1000h(틱마다 16픽셀)를 넘으면 가속을 끄고 그 속도를 유지한다.
; 입력: IX = 작업 영역. 파괴: AF, DE, HL.
z_ending_obj_move_capped_accel:
    ldy #$0B                        ; 6:B229 ld a,(ix+00bh)                     +0Bh 가속 중 표시
    lda (zIX),y
                                    ; 6:B22C or a
    beq r6_B22D                     ; 6:B22D call nz,obj_apply_accel            속도 += 가속도
    jsr z_obj_apply_accel
r6_B22D:
    ldy #$18                        ; 6:B230 ld h,(ix+018h)                     +17h/+18h 거리의 하위 16비트
    lda (zIX),y
    sta zH0
    ldy #$17                        ; 6:B233 ld l,(ix+017h)
    lda (zIX),y
    sta zL0
    ldy #$08                        ; 6:B236 ld d,(ix+008h)                     +7/+8 속도 (8.8)
    lda (zIX),y
    sta zD0
    ldy #$07                        ; 6:B239 ld e,(ix+007h)
    lda (zIX),y
    sta zE0
    cla                             ; 6:B23C xor a
    clc                             ; 6:B23D add hl,de                          거리 += 속도
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
    ldy #$19                        ; 6:B23E adc a,(ix+019h)                    올림을 최상위 바이트에 더한다
    adc (zIX),y
    sta (zIX),y                     ; 6:B241 ld (ix+019h),a                     +19h 거리의 최상위 바이트
    ldy #$18                        ; 6:B244 ld (ix+018h),h
    sax
    lda zH0
    sta (zIX),y
    sax
    ldy #$17                        ; 6:B247 ld (ix+017h),l
    sax
    lda zL0
    sta (zIX),y
    sax
    stz zL0                         ; 6:B24A ld hl,01000h                       속도 상한
    ldx #>$1000
    stx zH0
                                    ; 6:B24D or a
    sec                             ; 6:B24E sbc hl,de                          속도가 상한보다 크면 carry
    lda zL0
    sbc zE0
    lda zH0
    sbc zD0
    bcc r6_B250                     ; 6:B250 ret nc                             아직 상한 이하
    rts
r6_B250:
    ldy #$0B                        ; 6:B251 ld (ix+00bh),000h                  가속 끝
    cla
    sta (zIX),y
    rts                             ; 6:B255 ret

; ---- objB09_erase_all   원본 6:B2E2  (원본 파일 D2E2h)
; 부품 2(64x64 채우기)의 bit7을 켜서 불사조 자리를 지우게 한다.
z_objB09_erase_all:
    ldy #$30                        ; 6:B2E2 set 7,(ix+030h)                    +30h 부품 2의 종류. bit7 = 그리기 요청
    lda (zIX),y
    ora #$80
    sta (zIX),y
    rts                             ; 6:B2E6 ret

; ---- objB09_animate_4frames   원본 6:B2EC  (원본 파일 D2ECh)
; 불사조의 날개 그림을 8틱마다 바꾼다. 표를 3, 2, 1, 0 순서로 돈다.
; 입력: IX. 출력: ix+26h, ix+2Eh(부품 0·1의 원본 x). 파괴: AF, HL.
z_objB09_animate_4frames:
    ldy #$06                        ; 6:B2EC dec (ix+006h)                      +6 다음 그림까지의 틱
    sax
    lda (zIX),y
    dec a
    sta (zIX),y
    sax
    beq r6_B2EF                     ; 6:B2EF ret nz                             아직 같은 그림
    rts
r6_B2EF:
    lda #$08                        ; 6:B2F0 ld (ix+006h),008h
    sta (zIX),y
    ldy #$48                        ; 6:B2F4 ld a,(ix+048h)                     +48h 표의 색인
    lda (zIX),y
    dec a                           ; 6:B2F7 dec a
    bpl z_b06_L_B2FD                ; 6:B2F8 jp p,b06_L_B2FD                    0에서 더 줄이면 음수
    lda #$03                        ; 6:B2FB ld a,003h                          3으로 되돌린다
z_b06_L_B2FD:
    ldy #$48                        ; 6:B2FD ld (ix+048h),a
    sta (zIX),y
    ldx #<(d_tbl_objB09_pattern)    ; 6:B300 ld hl,tbl_objB09_pattern           원본 x의 표
    stx zL0
    ldx #>(d_tbl_objB09_pattern)
    stx zH0
    jsr z_read_word_table_hl        ; 6:B303 call read_word_table_hl
    ldy #$26                        ; 6:B306 ld (ix+026h),h                     +26h 부품 0(위 절반)의 원본 x
    sax
    lda zH0
    sta (zIX),y
    sax
    ldy #$2E                        ; 6:B309 ld (ix+02eh),l                     +2Eh 부품 1(아래 절반)의 원본 x
    sax
    lda zL0
    sta (zIX),y
    sax
    rts                             ; 6:B30C ret

; ---- ending_spawn_sparkles   원본 6:B35B  (원본 파일 D35Bh)
; 둘째 장면의 반짝이는 별(객체 A 타입 33h) 10개를 만든다. 먼저 이전 장면의 객체를 모두 지운다.
; 호출: ending_st4_setup_scene2. 파괴: AF, BC, DE, HL, IX.
z_ending_spawn_sparkles:
    jsr z_spawn_state_clear         ; 6:B35B call spawn_state_clear             객체 B(불사조)와 아이템을 비운다
    jsr z_enemyA_array_clear        ; 6:B35E call enemyA_array_clear            객체 A를 비운다
    ldx #$0A                        ; 6:B361 ld b,00ah                          객체 A의 칸 수와 같은 10개
    stx zB0
    ldx #$33                        ; 6:B363 ld c,033h                          타입 33h
    stx zC0
    ldx #<(d_tbl_ending_twinkle_init) ; 6:B365 ld hl,tbl_ending_twinkle_init      별의 위치표
    stx zL0
    ldx #>(d_tbl_ending_twinkle_init)
    stx zH0
z_b06_L_B368:
    lda (zHL0)                      ; 6:B368 ld e,(hl)                          E = 놓을 y
    sta zE0
    inc zL0                         ; 6:B369 inc hl
    bne m6_B369
    inc zH0
m6_B369:
    lda (zHL0)                      ; 6:B36A ld d,(hl)                          D = 놓을 x
    sta zD0
    inc zL0                         ; 6:B36B inc hl
    bne m6_B36B
    inc zH0
m6_B36B:
    ldx zB0                         ; 6:B36C push bc
    phx
    ldx zC0
    phx
    ldx zH0                         ; 6:B36D push hl
    phx
    ldx zL0
    phx
    jsr z_object_a_alloc            ; 6:B36E call object_a_alloc
    plx                             ; 6:B371 pop hl
    stx zL0
    plx
    stx zH0
    plx                             ; 6:B372 pop bc
    stx zC0
    plx
    stx zB0
    dec zB0                         ; 6:B373 djnz b06_L_B368
    bne z_b06_L_B368
    rts                             ; 6:B375 ret

; z_ending_spawn_sparkles_x = 원본 6:B35B (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_ending_spawn_sparkles_x:
    jsr z_spawn_state_clear_x       ; 6:B35B call spawn_state_clear             객체 B(불사조)와 아이템을 비운다
    jsr z_enemyA_array_clear_x      ; 6:B35E call enemyA_array_clear            객체 A를 비운다
    ldx #$0A                        ; 6:B361 ld b,00ah                          객체 A의 칸 수와 같은 10개
    stx zB1
    ldx #$33                        ; 6:B363 ld c,033h                          타입 33h
    stx zC1
    ldx #<(d_tbl_ending_twinkle_init) ; 6:B365 ld hl,tbl_ending_twinkle_init      별의 위치표
    stx zL1
    ldx #>(d_tbl_ending_twinkle_init)
    stx zH1

; z_b06_L_B368_x = 원본 6:B368 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_b06_L_B368_x:
    lda (zHL1)                      ; 6:B368 ld e,(hl)                          E = 놓을 y
    sta zE1
    inc zL1                         ; 6:B369 inc hl
    bne m6_B369_2
    inc zH1
m6_B369_2:
    lda (zHL1)                      ; 6:B36A ld d,(hl)                          D = 놓을 x
    sta zD1
    inc zL1                         ; 6:B36B inc hl
    bne m6_B36B_2
    inc zH1
m6_B36B_2:
    ldx zB1                         ; 6:B36C push bc
    phx
    ldx zC1
    phx
    ldx zH1                         ; 6:B36D push hl
    phx
    ldx zL1
    phx
    jsr z_object_a_alloc_x          ; 6:B36E call object_a_alloc
    plx                             ; 6:B371 pop hl
    stx zL1
    plx
    stx zH1
    plx                             ; 6:B372 pop bc
    stx zC1
    plx
    stx zB1
    dec zB1                         ; 6:B373 djnz b06_L_B368
    bne z_b06_L_B368_x
    rts                             ; 6:B375 ret

; ---- password_screen   원본 6:B3A8  (원본 파일 D3A8h)
; 암호 화면의 한 틱. g_password_step에 맞는 처리로 간다.
; 0 = 창을 열고 현재 암호 표시, 1 = HOME 키나 버튼 A 대기, 2 = 입력, 3 = 검사, 4 = 창 닫기, 5 = 끝.
; 아래로 이어지는 부분이 단계 0이다. 단계가 5가 되면 호출한 쪽이 다음 게임 상태로 넘긴다.
; 호출: 뱅크 0(45A7h, 뱅크 6이 매핑된 상태). 파괴: AF, BC, DE, HL과 보조 레지스터.
z_password_screen:
    lda g_password_step             ; 6:B3A8 ld a,(g_password_step)
    dec a                           ; 6:B3AB dec a
    beq z_b06_L_B40F                ; 6:B3AC jr z,b06_L_B40F                    단계 1: 키 대기
    dec a                           ; 6:B3AE dec a
    bne *+5                         ; 6:B3AF jp z,b06_L_B78C                    단계 2: 한 줄 입력
    jmp z_b06_L_B78C
    dec a                           ; 6:B3B2 dec a
    bne *+5                         ; 6:B3B3 jp z,password_check                단계 3: 키워드와 암호 검사
    jmp z_password_check
    dec a                           ; 6:B3B6 dec a
    bne *+5                         ; 6:B3B7 jp z,b06_L_BA36                    단계 4: 창 닫기
    jmp z_b06_L_BA36
    bmi *+5                         ; 6:B3BA jp p,b06_L_BA4A                    단계 5 이상: 할 일 없음. 단계 0은 음수라 통과
    jmp z_b06_L_BA4A
    ldx #<$1720                     ; 6:B3BD ld hl,01720h                       창 자리 x=17h, y=20h
    stx zL0
    ldx #>$1720
    stx zH0
    lda #$CC                        ; 6:B3C0 ld a,0cch                          테두리 색 (바이트에 2픽셀)
    ldx #<$D040                     ; 6:B3C2 ld bc,0d040h                       창 크기 폭 D0h, 높이 40h
    stx zC0
    ldx #>$D040
    stx zB0
    jsr z_popup_window_open         ; 6:B3C5 call popup_window_open             아래 화면을 페이지 1에 보관하고 채운다
    lda #$FF                        ; 6:B3C8 ld a,0ffh                          창 안쪽 색
    ldx #<$1923                     ; 6:B3CA ld hl,01923h                       테두리를 3픽셀 남긴 안쪽
    stx zL0
    ldx #>$1923
    stx zH0
    ldx #<$CA3A                     ; 6:B3CD ld bc,0ca3ah                       폭 CAh, 높이 3Ah
    stx zC0
    ldx #>$CA3A
    stx zB0
    jsr z_fill_rect_scrolled        ; 6:B3D0 call fill_rect_scrolled
    ldx #<(d_text_b06_B3EC)         ; 6:B3D3 ld hl,text_b06_B3EC                제목 「PASSWORD」
    stx zL0
    ldx #>(d_text_b06_B3EC)
    stx zH0
    jsr z_draw_text_list_scrolled   ; 6:B3D6 call draw_text_list_scrolled
    ldx #<(d_text_b06_B3F7)         ; 6:B3D9 ld hl,text_b06_B3F7                안내 「ENTRY>PUSH HOME KEY」
    stx zL0
    ldx #>(d_text_b06_B3F7)
    stx zH0
    jsr z_draw_text_list_scrolled   ; 6:B3DC call draw_text_list_scrolled
    jsr z_password_show_current_code ; 6:B3DF call password_show_current_code    현재 진행 상황의 암호
    lda #$49                        ; 6:B3E2 ld a,049h                          암호 화면의 사운드 49h
    jsr sound_request_filtered      ; 6:B3E4 call sound_request_filtered

; 암호 화면의 단계를 1 올린다. 단계 0~4가 함께 쓴다.
z_b06_L_B3E7:
    ldx #<g_password_step           ; 6:B3E7 ld hl,g_password_step
    stx zL0
    ldx #>g_password_step
    stx zH0
    lda (zHL0)                      ; 6:B3EA inc (hl)
    inc a
    sta (zHL0)
    rts                             ; 6:B3EB ret

; 암호 화면 단계 1: HOME 키면 입력 단계로, 버튼 A면 창 닫기로 간다.
z_b06_L_B40F:
    lda #$08                        ; 6:B40F ld a,008h                          키보드 행 8
    jsr q_SNSMAT                    ; 6:B411 call SNSMAT
    bit #$02                        ; 6:B414 bit 1,a                            bit1 = HOME. 눌리면 0
    beq z_b06_L_B42B                ; 6:B416 jr z,b06_L_B42B                    HOME이 눌림
    lda g_input_pressed             ; 6:B418 ld a,(g_input_pressed)
    and #$10                        ; 6:B41B and 010h                           버튼 A (스페이스 등)
    bne r6_B41D                     ; 6:B41D ret z                              아무것도 안 눌림
    rts
r6_B41D:
    lda #$5B                        ; 6:B41E ld a,05bh                          페이드아웃 뒤에 재생할 사운드
    sta g_snd_fade_next_id          ; 6:B420 ld (g_snd_fade_next_id),a
    lda #$04                        ; 6:B423 ld a,004h                          단계 4: 창 닫기
    sta g_password_step             ; 6:B425 ld (g_password_step),a
    jmp z_b06_L_BA36                ; 6:B428 jp b06_L_BA36                      같은 틱에 바로 닫기를 시도한다

; 안내 글과 표시한 암호를 지우고 단계 2(입력)로 간다.
z_b06_L_B42B:
    ldx #<(d_text_b06_B3F7)         ; 6:B42B ld hl,text_b06_B3F7                안내 글 자리를 빈칸으로 덮는다
    stx zL0
    ldx #>(d_text_b06_B3F7)
    stx zH0
    jsr z_erase_text_list_scrolled  ; 6:B42E call erase_text_list_scrolled
    ldx #<$3038                     ; 6:B431 ld de,03038h                       암호를 표시한 자리 x=30h, y=38h
    stx zE0
    ldx #>$3038
    stx zD0
    stz zC0                         ; 6:B434 ld c,000h                          글자 코드를 모두 0으로 만드는 마스크 = 지우기
    ldx #<(d_text_b06_B3F9)         ; 6:B436 ld hl,text_b06_B3F9                21칸 길이를 맞추는 데만 쓴다
    stx zL0
    ldx #>(d_text_b06_B3F9)
    stx zH0
    jsr z_draw_text_run_scrolled    ; 6:B439 call draw_text_run_scrolled
    bra z_b06_L_B3E7                ; 6:B43C jr b06_L_B3E7

; 암호 화면 단계 2: 키보드로 암호를 입력받는다. password_screen이 뛰어온다.
; CHGET이 키를 기다리는 동안 게임 틱은 이 호출 안에 머문다. RETURN을 누르면 다음 단계(판정)로 간다.
; 받는 글자는 0~9와 A~Z, 최대 21자. BS는 한 글자를 지운다.
; [이식] 키보드 입력 대신 화면의 가상 키보드를 쓴다.
;        원본 6:B78C~B7D2: call KILBUF / ld hl,g_password_input_pos / call draw_text_list_scrolled / call KILBUF / xor a / ld (KANAST),a … 모두 32개
z_b06_L_B78C:
    jmp q_password_keyboard         ; 6:B78C jp password_keyboard
